<?php
$host = "dbase.cs.jhu.edu";
$user = "415_26_alikroe1";
$pass = "khjM3rANaYStt3y2sDvO";
$name = "cs41526_alikroe1_db";
$questions = [
    1 => "Average S&P 500 by percentage of Republicans in the Senate and House since 1970",
    2 => "Mean female cancer cases in 2023: Republican vs Democratic governors",
    3 => "GDP vs personal income by state",
    4 => "Per capita personal income by governor's party and election cycle",
    5 => "Maximum daily S&P spread vs percent of House Democrats, by year",
    6 => "Average S&P 500 by president's party and unified vs divided government",
    7 => "National health expenditure as a share of GDP by president's party",
    8 => "Cancer rate: above vs below median health spending, by year",
    9 => "Cancer rate by percentage of neighboring states with Republican governors",
    10 => "S&P 500 vs national health expenditure",
    11 => "Mean S&P 500 in House majority flip years vs other years",
    12 => "10-year Treasury yield vs state health share of GDP",
    13 => "Top 3 states by per capita income each year, with governor's party",
    14 => "Members of Congress who served under more than one party",
    15 => "Female cancer cases per 100,000 in states with only Republican governors since 1990",
];

function h($v) { return htmlspecialchars($v ?? "NULL"); }

function fail($msg) {
    echo "<p><strong>" . h($msg) . "</strong></p></body></html>";
    exit;
}
?>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <meta name="color-scheme" content="light dark">
  <title>Query results</title>
  <style>
    body { font-family: Georgia, serif; margin: 2rem; }
    pre { overflow-x: auto; border: 1px solid gray; padding: 1rem; }
    table { border-collapse: collapse; margin-bottom: 1.5rem; }
    th, td { border: 1px solid gray; padding: .3rem .7rem; text-align: left; }
  </style>
</head>
<body>
<p><a href="Main_page.html">Choose another question</a></p>
<?php
$q = (int)($_POST["q"] ?? 0);
if ($q < 1 || $q > 15) fail("Please choose a question from the menu.");

$file = @file_get_contents("Baseline_Functionality.sql");
if ($file === false) fail("Could not read Baseline_Functionality.sql.");
if (!preg_match("/^--[ \\t]*Q{$q}[ \\t]*\\r?\\n(.*?)(?=^--[ \\t]*Q\\d|\\z)/ms", $file, $m)) fail("Q$q was not found in Baseline_functionality.sql.");
$shown = trim($m[1]);

$sql = preg_match('/^CALL .*?;/m', $shown, $call) ? $call[0] : $shown;

echo "<h1>Q$q</h1><p>" . h($questions[$q]) . "</p><h2>Results</h2>";

mysqli_report(MYSQLI_REPORT_OFF);
$db = mysqli_connect($host, $user, $pass, $name);
if (!$db) fail("Could not connect to the database.");

if (!mysqli_multi_query($db, $sql)) fail("Query failed: " . mysqli_error($db));

do {
    if ($result = mysqli_store_result($db)) {
        if (mysqli_num_rows($result) == 0) {
            echo "<p>The query returned no rows.</p>";
        } else {
            echo "<p>" . mysqli_num_rows($result) . " rows</p><table><tr>";
            foreach (mysqli_fetch_fields($result) as $f) echo "<th>" . h($f->name) . "</th>";
            echo "</tr>";
            while ($row = mysqli_fetch_row($result)) {
                echo "<tr>";
                foreach ($row as $v) echo "<td>" . h($v) . "</td>";
                echo "</tr>";
            }
            echo "</table>";
        }
        mysqli_free_result($result);
    }
} while (mysqli_more_results($db) && mysqli_next_result($db));

if (mysqli_errno($db)) echo "<p><strong>Query failed: " . h(mysqli_error($db)) . "</strong></p>";
mysqli_close($db);
?>
</body>
</html>
