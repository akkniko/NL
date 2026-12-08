#  Индивидуальная работа: 20 программ на 20 языках программирования.
#  Раздел 5.2 — Julia. Извлечение ссылок из HTML в Markdown.
#
#  Программа читает input.html, находит элементы <a href="...">текст</a>
#  (кавычки одинарные или двойные), удаляет вложенные теги из текста и
#  записывает ссылки в links.md в виде [текст](адрес).
#
#  Запуск:
#    julia main.jl

function strip_tags(text::AbstractString)
    return replace(text, r"<[^>]*>" => "")
end

function extract_links(html::AbstractString)
    pattern = Regex(
        "<a\\b[^>]*\\bhref\\s*=\\s*(?:\"([^\"]*)\"|'([^']*)')[^>]*>(.*?)</a\\s*>",
        "is",
    )

    links = String[]

    for m in eachmatch(pattern, html)
        href = m.captures[1] !== nothing ? m.captures[1] : m.captures[2]
        text = strip(strip_tags(m.captures[3]))
        push!(links, "[$text]($href)")
    end

    return links
end

function main()
    input_path = "input.html"
    output_path = "links.md"

    if !isfile(input_path)
        println(stderr, "ERROR: $input_path not found")
        exit(1)
    end

    html = read(input_path, String)
    links = extract_links(html)

    content = isempty(links) ? "" : join(links, "\n") * "\n"
    write(output_path, content)

    println("Extracted $(length(links)) link(s) to $output_path")
end

main()
