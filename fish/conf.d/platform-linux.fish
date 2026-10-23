# Native Linux-only configuration (WSL has its own file).
if test (uname) = Linux; and not string match -qi '*microsoft*' (uname -r)
    # Add native Linux settings here.
end
