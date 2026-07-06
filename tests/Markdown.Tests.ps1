$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$repo = Split-Path -Parent $here
. "$repo\lib\Markdown.ps1"

Describe 'Get-HtmlEscaped' {
    It 'escapes ampersand, less-than, greater-than' {
        Get-HtmlEscaped 'a & <b> > c' | Should Be 'a &amp; &lt;b&gt; &gt; c'
    }
    It 'returns empty string for null' {
        Get-HtmlEscaped $null | Should Be ''
    }
}

Describe 'ConvertTo-DashHtml' {
    It 'renders headings shifted one level down' {
        ConvertTo-DashHtml '# Title' | Should Be '<h2>Title</h2>'
        ConvertTo-DashHtml '## Sub' | Should Be '<h3>Sub</h3>'
    }
    It 'renders bold, inline code and links' {
        $html = ConvertTo-DashHtml 'a **b** `c` [d](https://e)'
        $html | Should Be '<p>a <strong>b</strong> <code>c</code> <a href="https://e">d</a></p>'
    }
    It 'escapes double quotes in link hrefs so they cannot break out of the attribute' {
        $html = ConvertTo-DashHtml '[d](https://e/"x)'
        $html | Should Be '<p><a href="https://e/&quot;x">d</a></p>'
    }
    It 'renders unordered lists' {
        $md = "- one`n- two"
        ConvertTo-DashHtml $md | Should Be "<ul>`n<li>one</li>`n<li>two</li>`n</ul>"
    }
    It 'renders ordered lists' {
        $md = "1. one`n2. two"
        ConvertTo-DashHtml $md | Should Be "<ol>`n<li>one</li>`n<li>two</li>`n</ol>"
    }
    It 'emits start="N" when an ordered list does not begin at 1' {
        $md = "3. three`n4. four"
        ConvertTo-DashHtml $md | Should Be "<ol start=`"3`">`n<li>three</li>`n<li>four</li>`n</ol>"
    }
    It 'closes a list when a paragraph follows' {
        $md = "- one`nafter"
        ConvertTo-DashHtml $md | Should Be "<ul>`n<li>one</li>`n</ul>`n<p>after</p>"
    }
    It 'renders fenced code blocks escaped and without inline formatting' {
        $md = '```' + "`n" + '$x **raw** <tag>' + "`n" + '```'
        $html = ConvertTo-DashHtml $md
        $html | Should Be ("<pre><code>`n" + '$x **raw** &lt;tag&gt;' + "`n</code></pre>")
    }
    It 'escapes raw HTML in paragraphs' {
        ConvertTo-DashHtml '<script>x</script>' | Should Be '<p>&lt;script&gt;x&lt;/script&gt;</p>'
    }
    It 'skips blank lines and returns empty for empty input' {
        ConvertTo-DashHtml '' | Should Be ''
        ConvertTo-DashHtml "`n`n" | Should Be ''
    }
    It 'closes an unterminated code fence at end of input' {
        $md = '```' + "`n" + 'x'
        ConvertTo-DashHtml $md | Should Be "<pre><code>`nx`n</code></pre>"
    }
}

Describe 'ConvertTo-DashHtml link scheme safety' {
    It 'drops the href for a javascript: link, rendering the text only' {
        ConvertTo-DashHtml '[x](javascript:alert1)' | Should Be '<p>x</p>'
    }
    It 'drops the href for a data: link' {
        ConvertTo-DashHtml '[x](data:text/html,evil)' | Should Be '<p>x</p>'
    }
    It 'drops the href for a vbscript: link' {
        ConvertTo-DashHtml '[x](vbscript:msgbox)' | Should Be '<p>x</p>'
    }
    It 'keeps http, https and obsidian links as anchors' {
        ConvertTo-DashHtml '[h](http://e)'          | Should Be '<p><a href="http://e">h</a></p>'
        ConvertTo-DashHtml '[o](obsidian://open?x)' | Should Be '<p><a href="obsidian://open?x">o</a></p>'
    }
    It 'keeps schemeless relative and anchor links' {
        ConvertTo-DashHtml '[r](./foo.md)' | Should Be '<p><a href="./foo.md">r</a></p>'
        ConvertTo-DashHtml '[a](#sec)'     | Should Be '<p><a href="#sec">a</a></p>'
    }
}
