# Interactive conversion of compatible plots

Interactive conversion of compatible plots

## Usage

``` r
mix_interactive(object,tooltip="all")
```

## Arguments

- object:

  A ggplot or Plotly widget.

- tooltip:

  Tooltip fields for ggplotly.

## Details

Complex ggplot layers may not translate identically. Inspect before
publication.

## Value

A Plotly widget.

## Examples

``` r
sp <- mix_spec(c("A", "B"))
d <- data.frame(A = rep(seq(0, 1, length.out = 5), each = 2))
d$B <- 1 - d$A
d$y <- with(d, 2*A + 4*B + 3*A*B) + rep(c(-.1, .1), 5)
f <- mix_fit("y", d, sp)
if (requireNamespace("plotly", quietly = TRUE)) {
  mix_interactive(mix_plot(f, "binary_response"))
}

{"x":{"data":[{"x":[0,0.034482758620689655,0.068965517241379309,0.10344827586206896,0.13793103448275862,0.17241379310344829,0.20689655172413793,0.24137931034482757,0.27586206896551724,0.31034482758620691,0.34482758620689657,0.37931034482758619,0.41379310344827586,0.44827586206896552,0.48275862068965514,0.51724137931034486,0.55172413793103448,0.58620689655172409,0.62068965517241381,0.65517241379310343,0.68965517241379315,0.72413793103448276,0.75862068965517238,0.7931034482758621,0.82758620689655171,0.86206896551724133,0.89655172413793105,0.93103448275862066,0.96551724137931028,1],"y":[4.0000000000000009,4.0309155766944125,4.0546967895362664,4.0713436385255655,4.0808561236623078,4.0832342449464933,4.0784780023781222,4.0665873959571943,4.0475624256837097,4.0214030915576702,3.9881093935790726,3.9476813317479196,3.9001189060642099,3.845422116527943,3.7835909631391202,3.7146254458977408,3.6385255648038051,3.5552913198573131,3.4649227110582643,3.3674197384066589,3.2627824019024971,3.1510107015457787,3.0321046373365044,2.9060642092746733,2.7728894173602856,2.6325802615933416,2.4851367419738408,2.3305588585017842,2.1688466111771709,2.0000000000000004],"text":[".x: 0.00000000<br />.prediction: 4.000000",".x: 0.03448276<br />.prediction: 4.030916",".x: 0.06896552<br />.prediction: 4.054697",".x: 0.10344828<br />.prediction: 4.071344",".x: 0.13793103<br />.prediction: 4.080856",".x: 0.17241379<br />.prediction: 4.083234",".x: 0.20689655<br />.prediction: 4.078478",".x: 0.24137931<br />.prediction: 4.066587",".x: 0.27586207<br />.prediction: 4.047562",".x: 0.31034483<br />.prediction: 4.021403",".x: 0.34482759<br />.prediction: 3.988109",".x: 0.37931034<br />.prediction: 3.947681",".x: 0.41379310<br />.prediction: 3.900119",".x: 0.44827586<br />.prediction: 3.845422",".x: 0.48275862<br />.prediction: 3.783591",".x: 0.51724138<br />.prediction: 3.714625",".x: 0.55172414<br />.prediction: 3.638526",".x: 0.58620690<br />.prediction: 3.555291",".x: 0.62068966<br />.prediction: 3.464923",".x: 0.65517241<br />.prediction: 3.367420",".x: 0.68965517<br />.prediction: 3.262782",".x: 0.72413793<br />.prediction: 3.151011",".x: 0.75862069<br />.prediction: 3.032105",".x: 0.79310345<br />.prediction: 2.906064",".x: 0.82758621<br />.prediction: 2.772889",".x: 0.86206897<br />.prediction: 2.632580",".x: 0.89655172<br />.prediction: 2.485137",".x: 0.93103448<br />.prediction: 2.330559",".x: 0.96551724<br />.prediction: 2.168847",".x: 1.00000000<br />.prediction: 2.000000"],"type":"scatter","mode":"lines","line":{"width":3.2125984251968505,"color":"rgba(0,114,178,1)","dash":"solid"},"hoveron":"points","showlegend":false,"xaxis":"x","yaxis":"y","hoverinfo":"text","frame":null},{"x":[0,0,0.25,0.25,0.5,0.5,0.75,0.75,1,1],"y":[3.8999999999999999,4.0999999999999996,3.9624999999999999,4.1624999999999996,3.6499999999999999,3.8500000000000001,2.9624999999999999,3.1625000000000001,1.8999999999999999,2.1000000000000001],"text":[".x: 0.00<br />.response: 3.9000",".x: 0.00<br />.response: 4.1000",".x: 0.25<br />.response: 3.9625",".x: 0.25<br />.response: 4.1625",".x: 0.50<br />.response: 3.6500",".x: 0.50<br />.response: 3.8500",".x: 0.75<br />.response: 2.9625",".x: 0.75<br />.response: 3.1625",".x: 1.00<br />.response: 1.9000",".x: 1.00<br />.response: 2.1000"],"type":"scatter","mode":"markers","marker":{"autocolorscale":false,"color":"rgba(255,255,255,1)","opacity":0.80000000000000004,"size":5.6692913385826778,"symbol":"circle","line":{"width":1.8897637795275593,"color":"rgba(64,64,64,1)"}},"hoveron":"points","showlegend":false,"xaxis":"x","yaxis":"y","hoverinfo":"text","frame":null}],"layout":{"margin":{"t":23.305936073059364,"r":7.3059360730593621,"b":37.260273972602747,"l":43.105022831050235},"paper_bgcolor":"rgba(255,255,255,1)","font":{"color":"rgba(0,0,0,1)","family":"sans","size":14.611872146118724},"xaxis":{"domain":[0,1],"automargin":true,"type":"linear","autorange":false,"range":[-0.050000000000000003,1.05],"tickmode":"array","ticktext":["0.00","0.25","0.50","0.75","1.00"],"tickvals":[0,0.25,0.5,0.75,1],"categoryorder":"array","categoryarray":["0.00","0.25","0.50","0.75","1.00"],"nticks":null,"ticks":"","tickcolor":null,"ticklen":3.6529680365296811,"tickwidth":0,"showticklabels":true,"tickfont":{"color":"rgba(77,77,77,1)","family":"sans","size":11.68949771689498},"tickangle":-0,"showline":false,"linecolor":null,"linewidth":0,"showgrid":true,"gridcolor":"rgba(235,235,235,1)","gridwidth":0.66417600664176002,"zeroline":false,"anchor":"y","title":{"text":"A (proportion)","font":{"color":"rgba(0,0,0,1)","family":"sans","size":14.611872146118724}},"hoverformat":".2f"},"yaxis":{"domain":[0,1],"automargin":true,"type":"linear","autorange":false,"range":[1.786875,4.2756249999999998],"tickmode":"array","ticktext":["2.0","2.5","3.0","3.5","4.0"],"tickvals":[2,2.5,3,3.5,4],"categoryorder":"array","categoryarray":["2.0","2.5","3.0","3.5","4.0"],"nticks":null,"ticks":"","tickcolor":null,"ticklen":3.6529680365296811,"tickwidth":0,"showticklabels":true,"tickfont":{"color":"rgba(77,77,77,1)","family":"sans","size":11.68949771689498},"tickangle":-0,"showline":false,"linecolor":null,"linewidth":0,"showgrid":true,"gridcolor":"rgba(235,235,235,1)","gridwidth":0.66417600664176002,"zeroline":false,"anchor":"x","title":{"text":"y","font":{"color":"rgba(0,0,0,1)","family":"sans","size":14.611872146118724}},"hoverformat":".2f"},"shapes":[],"showlegend":false,"legend":{"bgcolor":null,"bordercolor":null,"borderwidth":0,"font":{"color":"rgba(0,0,0,1)","family":"sans","size":11.68949771689498}},"hovermode":"closest","barmode":"relative"},"config":{"doubleClick":"reset","modeBarButtonsToAdd":["hoverclosest","hovercompare"],"showSendToCloud":false},"source":"A","attrs":{"1cdd2f1e78e7":{"x":{},"y":{},"type":"scatter"},"1cdd647126b6":{"x":{},"y":{}}},"cur_data":"1cdd2f1e78e7","visdat":{"1cdd2f1e78e7":["function (y) ","x"],"1cdd647126b6":["function (y) ","x"]},"highlight":{"on":"plotly_click","persistent":false,"dynamic":false,"selectize":false,"opacityDim":0.20000000000000001,"selected":{"opacity":1},"debounce":0},"shinyEvents":["plotly_hover","plotly_click","plotly_selected","plotly_relayout","plotly_brushed","plotly_brushing","plotly_clickannotation","plotly_doubleclick","plotly_deselect","plotly_afterplot","plotly_sunburstclick"],"base_url":"https://plot.ly"},"evals":[],"jsHooks":[]}
```
