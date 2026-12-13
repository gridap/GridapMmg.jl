# The Julia code of a README, for the tests and the documentation images.
#
# Returns the ```julia blocks of the Markdown file `path`, except the ones right
# after a `<!-- norun -->` line, as one Julia program. Every other line is
# blank, so that line numbers in errors are the ones of the file.
function readme_code(path)
  lines = readlines(path)
  code = fill("", length(lines))
  in_code = false
  run = true
  for (i, line) in enumerate(lines)
    if in_code
      if startswith(line, "```")
        in_code = false
      elseif run
        code[i] = line
      end
    elseif startswith(line, "```julia")
      in_code = true
      run = i == 1 || strip(lines[i-1]) != "<!-- norun -->"
    end
  end
  return join(code, '\n')
end

# Runs the code of the README in a new module, in a temporary directory (for
# the files it writes), and returns the module
function run_readme(path; name = :Readme)
  mod = Module(name)
  code = readme_code(path)
  mktempdir() do dir
    cd(dir) do
      Base.include_string(mod, code, path)
    end
  end
  return mod
end
