#!/usr/bin/env ruby
# Genera los CV: _cv/contenido/*.yml -> _cv/html/*.html -> cvs/*.pdf (Chrome headless).
#   ruby _cv/construir.rb            # todos
#   ruby _cv/construir.rb techlead   # solo los que coincidan
# _cv/ empieza con "_": GitHub Pages (Jekyll) no lo publica.
require "yaml"
require "erb"
require "cgi"
require "fileutils"

RAIZ = __dir__
SITIO = File.expand_path("..", RAIZ)
CHROME = ENV.fetch("CHROME") do
  [
    "C:/Program Files/Google/Chrome/Application/chrome.exe",
    "/usr/bin/google-chrome",
    "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
  ].find { File.exist?(_1) } or abort "No encuentro Chrome: define CHROME"
end

def h(texto) = CGI.escapeHTML(texto.to_s)
# `código` en el contenido se muestra en monoespaciada
def texto(texto) = h(texto).gsub(/`([^`]+)`/) { "<code>#{$1}</code>" }

plantilla = ERB.new(File.read(File.join(RAIZ, "plantilla.html.erb"), encoding: "UTF-8"), trim_mode: "-")
FileUtils.mkdir_p(File.join(RAIZ, "html"))

Dir[File.join(RAIZ, "contenido", "*.yml")].sort.each do |ruta|
  next unless ARGV.empty? || ARGV.any? { File.basename(ruta).include?(_1) }

  cv = YAML.load_file(ruta)
  html = File.join(RAIZ, "html", "#{cv["archivo"]}.html")
  File.write(html, plantilla.result(binding), encoding: "UTF-8")

  pdf = File.join(SITIO, "cvs", "#{cv["archivo"]}.pdf")
  system(CHROME, "--headless", "--disable-gpu", "--no-pdf-header-footer",
         "--virtual-time-budget=5000", "--print-to-pdf=#{pdf}", "file:///#{File.expand_path(html)}",
         exception: true, err: File::NULL)
  puts "#{File.basename(ruta)} -> cvs/#{File.basename(pdf)}"
end
