# WSL-only configuration. Windows executables remain available through WSL interop.
if test (uname) = Linux; and string match -qi '*microsoft*' (uname -r)
    command -q wslview; and set --export BROWSER wslview
end
