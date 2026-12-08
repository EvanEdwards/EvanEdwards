def px(i): 60 + i*16.25;
def py(i): 82 + i*16.25;
def rect(x;y;c): "<rect x='\(x)' y='\(y)' width='12.5' height='12.5' rx='3' fill='\(c)'/>";
def txt(x;y;a;s): "<text x='\(x)' y='\(y)' \(a)>\(s)</text>";

["#28282a","#59432a","#8f612c","#ca8325","#ffa100"] as $pal
| {NONE:0,FIRST_QUARTILE:1,SECOND_QUARTILE:2,THIRD_QUARTILE:3,FOURTH_QUARTILE:4} as $lv
| .data.user.contributionsCollection.contributionCalendar as $c
| ($c.weeks | map(.contributionDays)) as $w
| [$w[][].contributionCount] as $n
| (reduce $n[] as $x ([0,0]; (if $x>0 then .[0]+1 else 0 end) as $r | [$r, ([.[1],$r]|max)])) as $s
# an empty "today" does not break the current streak
| (if $n[-1]==0 then (reduce $n[:-1][] as $x (0; if $x>0 then .+1 else 0 end)) else $s[0] end) as $cur
| [$w|to_entries[]|{i:.key, m:(.value[0].date+"T00:00:00Z"|fromdate|strftime("%b"))}] as $m
| [range(0;$m|length) | select(.==0 or $m[.].m!=$m[.-1].m) | $m[.]] as $l
| "<svg xmlns='http://www.w3.org/2000/svg' width='943' height='245' viewBox='0 0 943 245' font-family='ui-monospace,SFMono-Regular,Menlo,Consolas,monospace' font-size='12' fill='#a0a0a5'>",
  "<rect x='.5' y='.5' width='942' height='244' rx='8' fill='#1e1e20' stroke='#2e2e31'/>",
  "<circle cx='30' cy='34' r='5' fill='\($pal[4])'/>",
  txt(42;39;"font-size='14' fill='#ebebeb'";"@EvanEdwards"),
  txt(918;39;"font-size='15' font-weight='bold' fill='#ebebeb' text-anchor='end'";"GitHub"),
  # drop a label that would collide with its successor
  (range(0;$l|length) as $k | select($k==($l|length)-1 or $l[$k+1].i-$l[$k].i>2)
    | txt(px($l[$k].i);73;"font-family='sans-serif'";$l[$k].m)),
  (["Mon",1],["Wed",3],["Fri",5] | txt(25;py(.[1])+11;"font-family='sans-serif'";.[0])),
  ($w|to_entries[] | .key as $i | .value[]
    | rect(px($i);py(.weekday);$pal[$lv[.contributionLevel]])),
  txt(25;225;"";"<tspan fill='#ebebeb'>\($c.totalContributions)</tspan> contributions in the last year · longest streak <tspan fill='#ebebeb'>\($s[1])</tspan> days · <tspan fill='\($pal[4])'>●</tspan> current <tspan fill='#ebebeb'>\($cur)</tspan>"),
  txt(774;225;"font-family='sans-serif'";"Less"),
  (range(5) | rect(806+.*16.25;214;$pal[.])),
  txt(890;225;"font-family='sans-serif'";"More"),
  "</svg>"
