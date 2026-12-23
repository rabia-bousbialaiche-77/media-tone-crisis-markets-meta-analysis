<#
.SYNOPSIS
    PRISMA 2020 Systematic Literature Harvest, Deduplication, Screening & Bibliometric Analysis
    Target Project: Media Sentiment, Investor Behavior, and Financial Market Efficiency in Crisis Regimes (2008-2026)
    Data Source: OpenAlex API (Open, Reproducible Scholarly Graph)
#>

[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$ErrorActionPreference = "Stop"

$proj = Split-Path -Parent $PSScriptRoot
$rawDir = "$proj\data\raw"
$procDir = "$proj\data\processed"
$tabDir = "$proj\output\tables"
$figDir = "$proj\output\figures"

$headers = @{
    "User-Agent" = "media-tone-meta-analysis/1.0"
}

$selectFields = "id,doi,title,publication_year,cited_by_count,primary_location,authorships,keywords,primary_topic,type,open_access"

# Two complementary, reproducible PRISMA search blocks executed on OpenAlex
$queries = @(
    @{
        Name = "Core_MediaSentiment_FinancialCrises"
        Query = '("media sentiment" OR "news sentiment" OR "media tone" OR "news tone" OR "financial media" OR "financial news" OR "financial journalism" OR "business press" OR "newspaper sentiment" OR "social media sentiment") AND ("financial crisis" OR "market crisis" OR "banking crisis" OR "systemic crisis" OR "sovereign debt crisis" OR "recession" OR "COVID-19" OR "pandemic" OR "market panic") AND ("stock market" OR "financial markets" OR "stock returns" OR "market volatility" OR "market efficiency" OR "investor sentiment" OR "investor behavior" OR "herding" OR "crash risk" OR "market liquidity")'
    },
    @{
        Name = "Geopolitical_Energy_Inflation_MediaMarkets"
        Query = '("media sentiment" OR "news sentiment" OR "media coverage" OR "financial media" OR "financial news" OR "news tone") AND ("geopolitical risk" OR "energy crisis" OR "oil shock" OR "inflation" OR "monetary policy" OR "Strait of Hormuz" OR "crude oil") AND ("stock market" OR "financial markets" OR "volatility" OR "investor sentiment" OR "inflation expectations" OR "spillover" OR "connectedness")'
    }
)

$allRawRecords = New-Object System.Collections.ArrayList
$queryCounts = @{}

foreach ($q in $queries) {
    $encoded = [uri]::EscapeDataString($q.Query)
    $page = 1
    $perPage = 100
    $maxPages = 4 # Up to 400 highest-relevance/cited records per block (full coverage if <= 400)
    $blockCount = 0

    Write-Output "=== Querying Block: $($q.Name) ==="
    while ($page -le $maxPages) {
        $url = "https://api.openalex.org/works?filter=title_and_abstract.search:$encoded,publication_year:2008-2026,type:article,language:en&select=$selectFields&sort=cited_by_count:desc&per-page=$perPage&page=$page"
        try {
            $resp = Invoke-WebRequest -Uri $url -Headers $headers -UseBasicParsing -TimeoutSec 25
            $json = $resp.Content | ConvertFrom-Json
            if ($page -eq 1) {
                $totalMeta = [int]$json.meta.count
                $queryCounts[$q.Name] = $totalMeta
                Write-Output "  Total OpenAlex matches: $totalMeta"
            }
            if (-not $json.results -or $json.results.Count -eq 0) { break }

            foreach ($w in $json.results) {
                $srcName = ""
                $srcType = ""
                $issn = ""
                $publisher = ""
                if ($w.primary_location -and $w.primary_location.source) {
                    $srcName = [string]$w.primary_location.source.display_name
                    $srcType = [string]$w.primary_location.source.type
                    $issn = [string]$w.primary_location.source.issn_l
                    $publisher = [string]$w.primary_location.source.host_organization_name
                }

                $firstAuthor = ""
                $authorList = @()
                $countryList = @()
                if ($w.authorships) {
                    foreach ($a in $w.authorships) {
                        if ($a.author -and $a.author.display_name) {
                            $authorList += $a.author.display_name
                        }
                        if ($a.countries) {
                            foreach ($c in $a.countries) {
                                if ($c -and ($countryList -notcontains $c)) { $countryList += $c }
                            }
                        }
                    }
                    if ($authorList.Count -gt 0) { $firstAuthor = $authorList[0] }
                }

                $kwList = @()
                if ($w.keywords) {
                    foreach ($k in $w.keywords) {
                        if ($k.display_name) { $kwList += $k.display_name }
                    }
                }

                $topicName = ""
                $subfield = ""
                $field = ""
                $domain = ""
                if ($w.primary_topic) {
                    $topicName = [string]$w.primary_topic.display_name
                    if ($w.primary_topic.subfield) { $subfield = [string]$w.primary_topic.subfield.display_name }
                    if ($w.primary_topic.field) { $field = [string]$w.primary_topic.field.display_name }
                    if ($w.primary_topic.domain) { $domain = [string]$w.primary_topic.domain.display_name }
                }

                $isOA = $false
                if ($w.open_access) { $isOA = [bool]$w.open_access.is_oa }

                $rec = [PSCustomObject]@{
                    query_block      = $q.Name
                    openalex_id      = [string]$w.id
                    doi              = [string]$w.doi
                    title            = ([string]$w.title -replace "[\r\n]+", " ").Trim()
                    publication_year = [int]$w.publication_year
                    cited_by_count   = [int]$w.cited_by_count
                    journal          = $srcName
                    source_type      = $srcType
                    issn_l           = $issn
                    publisher        = $publisher
                    first_author     = $firstAuthor
                    authors          = ($authorList -join "; ")
                    countries        = ($countryList -join "; ")
                    keywords         = ($kwList -join "; ")
                    primary_topic    = $topicName
                    subfield         = $subfield
                    field            = $field
                    domain           = $domain
                    is_oa            = $isOA
                }
                [void]$allRawRecords.Add($rec)
                $blockCount++
            }
            Write-Output "  Harvested page $page ($($json.results.Count) records; block subtotal: $blockCount)"
            if ($json.results.Count -lt $perPage) { break }
            $page++
            Start-Sleep -Milliseconds 350
        } catch {
            Write-Warning "  Stopped at page $page due to: $($_.Exception.Message)"
            break
        }
    }
}

Write-Output "Total raw harvested records across blocks: $($allRawRecords.Count)"
$allRawRecords | Export-Csv -Path "$rawDir\openalex_raw_records.csv" -NoTypeInformation -Encoding UTF8

# ==============================================================================
# STAGE 2: PRISMA 2020 DEDUPLICATION
# ==============================================================================
$seenIds = @{}
$seenDois = @{}
$seenTitles = @{}
$uniqueRecords = New-Object System.Collections.ArrayList
$duplicateCount = 0

foreach ($r in $allRawRecords) {
    $normTitle = ($r.title.ToLower() -replace "[^a-z0-9]", "")
    $normDoi = if ($r.doi) { $r.doi.ToLower().Trim() } else { "" }

    $isDup = $false
    if ($seenIds.ContainsKey($r.openalex_id)) { $isDup = $true }
    elseif ($normDoi -ne "" -and $seenDois.ContainsKey($normDoi)) { $isDup = $true }
    elseif ($normTitle.Length -gt 20 -and $seenTitles.ContainsKey($normTitle)) { $isDup = $true }

    if ($isDup) {
        $duplicateCount++
    } else {
        $seenIds[$r.openalex_id] = $true
        if ($normDoi -ne "") { $seenDois[$normDoi] = $true }
        if ($normTitle.Length -gt 20) { $seenTitles[$normTitle] = $true }
        [void]$uniqueRecords.Add($r)
    }
}

Write-Output "Duplicates removed: $duplicateCount | Unique records screened: $($uniqueRecords.Count)"

# ==============================================================================
# STAGE 3: PRISMA 2020 TRANSPARENT SCREENING & ELIGIBILITY ASSESSMENT
# ==============================================================================
$included = New-Object System.Collections.ArrayList
$excluded = New-Object System.Collections.ArrayList

$ecCounts = @{
    "EC4_NonPeerReviewed_Preprint_WP" = 0
    "EC2_OffDomain_NonFinanceMarket"  = 0
    "EC1_Missing_Media_Construct"     = 0
    "EC3_Missing_Market_Or_Crisis"    = 0
}

$mediaPattern = "media|news|journalis|press|sentiment|twitter|tweet|reddit|social media|headline|narrative|tone|newspaper|bloomberg|reuters|wall street journal|financial times|finbert|text|nlp|llm|attention|rumor|infodemic"
$marketPattern = "stock|market|equit|asset|return|volatilit|investor|trading|herding|liquidit|crash|bond|oil|energy|gold|bitcoin|crypto|forex|exchange rate|inflation|monetary|bank|credit|financ|spillover|connectedness|portfolio|hedge|safe haven|pricing|efficiency|bubble|panic|risk"
$crisisPattern = "crisis|crises|covid|pandemic|recession|shock|panic|crash|war|geopolit|conflict|inflation|turmoil|stress|disruption|downturn|contagion|uncertainty|hormuz|ukraine|russia|subprime|sovereign|bank run|collapse|volatility"
$nonJournalPattern = "ssrn|working paper|arxiv|biorxiv|medrxiv|preprint|mpra|nber|cepr|imf working|bis working|repec|zenodo|thesis|dissertation|proceedings"
$allowedFields = @("Economics, Econometrics and Finance", "Business, Management and Accounting", "Social Sciences", "Decision Sciences", "Computer Science", "Mathematics", "Multidisciplinary", "Energy")

$studyIdx = 1

foreach ($r in $uniqueRecords) {
    $jLower = $r.journal.ToLower()
    $textBlob = ($r.title + " " + $r.keywords + " " + $r.primary_topic).ToLower()

    # Check EC4: Must be peer-reviewed journal (not working paper / preprint / empty source)
    if ([string]::IsNullOrWhiteSpace($r.journal) -or ($r.source_type -ne "" -and $r.source_type -ne "journal") -or ($jLower -match $nonJournalPattern)) {
        $ecCounts["EC4_NonPeerReviewed_Preprint_WP"]++
        [void]$excluded.Add([PSCustomObject]@{
            openalex_id = $r.openalex_id; doi = $r.doi; year = $r.publication_year; journal = $r.journal; title = $r.title
            exclusion_code = "EC4_NonPeerReviewed_Preprint_WP"; reason = "Repository, working paper, preprint, or non-journal source"
        })
        continue
    }

    # Check EC2: Off-domain (e.g., pure medicine, clinical health, agriculture without finance/economics)
    $isFinanceField = ($allowedFields -contains $r.field) -or ($jLower -match "financ|econom|business|market|energy|journalis|media|communic|bank|account|management|risk|invest")
    if (-not $isFinanceField) {
        $ecCounts["EC2_OffDomain_NonFinanceMarket"]++
        [void]$excluded.Add([PSCustomObject]@{
            openalex_id = $r.openalex_id; doi = $r.doi; year = $r.publication_year; journal = $r.journal; title = $r.title
            exclusion_code = "EC2_OffDomain_NonFinanceMarket"; reason = "Off-domain field ($($r.field)) with non-financial scope"
        })
        continue
    }

    # Check EC1: Explicit media/news/sentiment construct in title/keywords/topic
    if ($textBlob -notmatch $mediaPattern) {
        $ecCounts["EC1_Missing_Media_Construct"]++
        [void]$excluded.Add([PSCustomObject]@{
            openalex_id = $r.openalex_id; doi = $r.doi; year = $r.publication_year; journal = $r.journal; title = $r.title
            exclusion_code = "EC1_Missing_Media_Construct"; reason = "No explicit media/news/sentiment construct in core metadata"
        })
        continue
    }

    # Check EC3: Explicit financial market/investor outcome AND crisis/shock/stress framing
    if (($textBlob -notmatch $marketPattern) -or ($textBlob -notmatch $crisisPattern)) {
        $ecCounts["EC3_Missing_Market_Or_Crisis"]++
        [void]$excluded.Add([PSCustomObject]@{
            openalex_id = $r.openalex_id; doi = $r.doi; year = $r.publication_year; journal = $r.journal; title = $r.title
            exclusion_code = "EC3_Missing_Market_Or_Crisis"; reason = "Lacks explicit financial market/investor outcome or crisis/shock context"
        })
        continue
    }

    # ==========================================================================
    # TAXONOMY CLASSIFICATION FOR INCLUDED STUDIES
    # ==========================================================================
    # 1. Crisis Regime
    $crisisClass = "General_Financial_Crisis_Multi"
    if ($textBlob -match "covid|pandemic|coronavirus|outbreak|lockdown") { $crisisClass = "COVID-19_Pandemic" }
    elseif ($textBlob -match "geopolit|war|ukraine|russia|hormuz|oil shock|energy crisis|crude oil|middle east|conflict") { $crisisClass = "Geopolitical_Energy_Shock" }
    elseif ($textBlob -match "inflation|monetary policy|interest rate|central bank|fed|ecb") { $crisisClass = "Inflation_Monetary_Shock" }
    elseif ($textBlob -match "2008|subprime|global financial crisis|lehman|sovereign debt|eurozone|banking crisis|bank run|svb") { $crisisClass = "GFC_Banking_Sovereign" }

    # 2. Media Channel
    $channelClass = "Legacy_News_Financial_Media"
    $hasSocial = ($textBlob -match "social media|twitter|tweet|reddit|weibo|stocktwits|microblog|youtube|tiktok|online forum|user-generated")
    $hasNews = ($textBlob -match "newspaper|financial news|news media|journalis|press|headline|news sentiment|media coverage|bloomberg|reuters|wall street journal")
    if ($hasSocial -and $hasNews) { $channelClass = "Hybrid_News_and_Social" }
    elseif ($hasSocial) { $channelClass = "Social_Digital_Media" }
    elseif ($textBlob -match "algorithm|high-frequency|machine-readable|automated news") { $channelClass = "Algorithmic_News_Feeds" }

    # 3. Sentiment / NLP Method
    $methodClass = "Text_Index_or_Lexicon"
    if ($textBlob -match "llm|gpt|bert|finbert|transformer|deep learning|neural|lstm|large language") { $methodClass = "DeepLearning_Transformer_LLM" }
    elseif ($textBlob -match "machine learning|random forest|svm|naive bayes|natural language processing|nlp|big data|text mining") { $methodClass = "Classical_ML_NLP" }
    elseif ($textBlob -match "ravenpack|thomson reuters|bloomberg sentiment|epu|gpr|news index") { $methodClass = "Commercial_or_Policy_NewsIndex" }

    # 4. Primary Market / Investor Outcome
    $outcomeClass = "Returns_and_Predictability"
    if ($textBlob -match "spillover|connectedness|contagion|co-movement|network") { $outcomeClass = "Spillovers_and_Contagion" }
    elseif ($textBlob -match "volatilit|vix|ovx|garch|turbulence|risk") { $outcomeClass = "Volatility_and_Risk" }
    elseif ($textBlob -match "herding|panic|attention|trust|behavior|behaviour|retail investor") { $outcomeClass = "Investor_Behavior_Herding" }
    elseif ($textBlob -match "inflation expectation|bond|yield|monetary") { $outcomeClass = "Inflation_and_Rates" }
    elseif ($textBlob -match "crash risk|liquidity|short|trading volume") { $outcomeClass = "CrashRisk_and_Liquidity" }

    # 5. Asset Class
    $assetClass = "Equities_StockMarket"
    if ($textBlob -match "crude oil|energy|commodity|gold|agricultural|gas") { $assetClass = "Energy_and_Commodities" }
    elseif ($textBlob -match "bitcoin|crypto|ethereum|digital asset") { $assetClass = "Crypto_Assets" }
    elseif ($textBlob -match "bond|sovereign|treasury|yield|credit|bank") { $assetClass = "Bonds_and_Banking" }
    elseif ($textBlob -match "exchange rate|forex|currency") { $assetClass = "Foreign_Exchange" }

    $sid = "S" + $studyIdx.ToString("000")
    $studyIdx++

    [void]$included.Add([PSCustomObject]@{
        study_id         = $sid
        openalex_id      = $r.openalex_id
        doi              = $r.doi
        title            = $r.title
        publication_year = $r.publication_year
        cited_by_count   = $r.cited_by_count
        journal          = $r.journal
        publisher        = $r.publisher
        first_author     = $r.first_author
        authors          = $r.authors
        countries        = $r.countries
        keywords         = $r.keywords
        primary_topic    = $r.primary_topic
        field            = $r.field
        crisis_regime    = $crisisClass
        media_channel    = $channelClass
        sentiment_method = $methodClass
        outcome_category = $outcomeClass
        asset_class      = $assetClass
        is_oa            = $r.is_oa
    })
}

Write-Output "Included studies: $($included.Count) | Excluded studies: $($excluded.Count)"
$included | Export-Csv -Path "$procDir\screened_included_corpus.csv" -NoTypeInformation -Encoding UTF8
$excluded | Export-Csv -Path "$procDir\excluded_records_log.csv" -NoTypeInformation -Encoding UTF8

# Save PRISMA Flow Counts
$prismaFlow = [PSCustomObject]@{
    harvest_date                     = (Get-Date -Format "yyyy-MM-dd")
    database                         = "OpenAlex (Open Scholarly Graph)"
    query_block_1_total_matches      = $queryCounts["Core_MediaSentiment_FinancialCrises"]
    query_block_2_total_matches      = $queryCounts["Geopolitical_Energy_Inflation_MediaMarkets"]
    records_identified_harvested     = $allRawRecords.Count
    duplicates_removed               = $duplicateCount
    records_screened                 = $uniqueRecords.Count
    records_excluded_total           = $excluded.Count
    excluded_non_peer_reviewed       = $ecCounts["EC4_NonPeerReviewed_Preprint_WP"]
    excluded_off_domain              = $ecCounts["EC2_OffDomain_NonFinanceMarket"]
    excluded_no_media_construct      = $ecCounts["EC1_Missing_Media_Construct"]
    excluded_no_market_or_crisis     = $ecCounts["EC3_Missing_Market_Or_Crisis"]
    studies_included_in_synthesis    = $included.Count
}
$prismaFlow | ConvertTo-Json -Depth 4 | Set-Content -Path "$procDir\prisma_flow_counts.json" -Encoding UTF8

# ==============================================================================
# STAGE 4: BIBLIOMETRIC AGGREGATIONS
# ==============================================================================
# 4.1 Annual trend 2008-2026
$yearTable = for ($y = 2008; $y -le 2026; $y++) {
    $sub = @($included | Where-Object { $_.publication_year -eq $y })
    $cites = ($sub | Measure-Object -Property cited_by_count -Sum).Sum
    if (-not $cites) { $cites = 0 }
    [PSCustomObject]@{ year = $y; publications = $sub.Count; total_citations = [int]$cites }
}
$yearTable | Export-Csv -Path "$tabDir\table1_annual_publications_2008_2026.csv" -NoTypeInformation -Encoding UTF8

# 4.2 Top Journals
$topJournals = $included | Group-Object journal | ForEach-Object {
    $cSum = ($_.Group | Measure-Object -Property cited_by_count -Sum).Sum
    [PSCustomObject]@{
        journal         = $_.Name
        articles        = $_.Count
        total_citations = [int]$cSum
        avg_citations   = [math]::Round($cSum / $_.Count, 1)
    }
} | Sort-Object -Property @{Expression="articles";Descending=$true}, @{Expression="total_citations";Descending=$true}
$topJournals | Select-Object -First 25 | Export-Csv -Path "$tabDir\table2_top_journals.csv" -NoTypeInformation -Encoding UTF8

# 4.3 Crisis Regime Distribution
$crisisStats = $included | Group-Object crisis_regime | ForEach-Object {
    $cSum = ($_.Group | Measure-Object -Property cited_by_count -Sum).Sum
    [PSCustomObject]@{
        crisis_regime   = $_.Name
        articles        = $_.Count
        share_pct       = [math]::Round(100.0 * $_.Count / $included.Count, 1)
        total_citations = [int]$cSum
    }
} | Sort-Object articles -Descending
$crisisStats | Export-Csv -Path "$tabDir\table3_crisis_regimes.csv" -NoTypeInformation -Encoding UTF8

# 4.4 Media Channel Distribution
$channelStats = $included | Group-Object media_channel | ForEach-Object {
    $cSum = ($_.Group | Measure-Object -Property cited_by_count -Sum).Sum
    [PSCustomObject]@{
        media_channel   = $_.Name
        articles        = $_.Count
        share_pct       = [math]::Round(100.0 * $_.Count / $included.Count, 1)
        total_citations = [int]$cSum
    }
} | Sort-Object articles -Descending
$channelStats | Export-Csv -Path "$tabDir\table4_media_channels.csv" -NoTypeInformation -Encoding UTF8

# 4.5 Sentiment Method Distribution
$methodStats = $included | Group-Object sentiment_method | ForEach-Object {
    $cSum = ($_.Group | Measure-Object -Property cited_by_count -Sum).Sum
    [PSCustomObject]@{
        sentiment_method = $_.Name
        articles         = $_.Count
        share_pct        = [math]::Round(100.0 * $_.Count / $included.Count, 1)
        total_citations  = [int]$cSum
    }
} | Sort-Object articles -Descending
$methodStats | Export-Csv -Path "$tabDir\table5_sentiment_methods.csv" -NoTypeInformation -Encoding UTF8

# 4.6 Outcome & Asset Distributions
$outcomeStats = $included | Group-Object outcome_category | ForEach-Object {
    [PSCustomObject]@{ outcome_category = $_.Name; articles = $_.Count; share_pct = [math]::Round(100.0 * $_.Count / $included.Count, 1) }
} | Sort-Object articles -Descending
$outcomeStats | Export-Csv -Path "$tabDir\table6_market_outcomes.csv" -NoTypeInformation -Encoding UTF8

$assetStats = $included | Group-Object asset_class | ForEach-Object {
    [PSCustomObject]@{ asset_class = $_.Name; articles = $_.Count; share_pct = [math]::Round(100.0 * $_.Count / $included.Count, 1) }
} | Sort-Object articles -Descending
$assetStats | Export-Csv -Path "$tabDir\table7_asset_classes.csv" -NoTypeInformation -Encoding UTF8

# 4.7 Country Productivity
$countryMap = @{}
foreach ($item in $included) {
    if ($item.countries) {
        foreach ($c in ($item.countries -split "; ")) {
            if ($c) {
                if (-not $countryMap.ContainsKey($c)) { $countryMap[$c] = 0 }
                $countryMap[$c]++
            }
        }
    }
}
$topCountries = $countryMap.GetEnumerator() | ForEach-Object {
    [PSCustomObject]@{ country_code = $_.Key; articles = $_.Value }
} | Sort-Object articles -Descending | Select-Object -First 20
$topCountries | Export-Csv -Path "$tabDir\table8_top_countries.csv" -NoTypeInformation -Encoding UTF8

# 4.8 Top 25 Cited Included Studies
$topPapers = $included | Sort-Object cited_by_count -Descending | Select-Object -First 25 study_id, publication_year, cited_by_count, first_author, journal, crisis_regime, media_channel, outcome_category, doi, title
$topPapers | Export-Csv -Path "$tabDir\table9_top25_cited_studies.csv" -NoTypeInformation -Encoding UTF8

Write-Output "=== SUMMARY REPORT ==="
Write-Output ($prismaFlow | ConvertTo-Json)
Write-Output "`n--- Top 10 Journals ---"
$topJournals | Select-Object -First 10 | Format-Table -AutoSize | Out-String | Write-Output
Write-Output "--- Crisis Regimes ---"
$crisisStats | Format-Table -AutoSize | Out-String | Write-Output
Write-Output "--- Media Channels ---"
$channelStats | Format-Table -AutoSize | Out-String | Write-Output
Write-Output "--- Sentiment Methods ---"
$methodStats | Format-Table -AutoSize | Out-String | Write-Output
Write-Output "--- Market Outcomes ---"
$outcomeStats | Format-Table -AutoSize | Out-String | Write-Output
