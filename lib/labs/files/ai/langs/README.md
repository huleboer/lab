# langs: one small tool, five languages

Course modules 14b and 16c. `SPEC.md` says what `diskalert` does. Each folder has a first draft that looks finished and isn't:
the faults are planted, of the kinds AI drafts often have.

    ./test.sh python3 python/diskalert.py    the same eight cases, for any language
    ./check.sh python                        linters and tests: python, go, cpp, bash, ansible (all without arguments)

`ansible/` installs a configuration file and a token in `out/`; no root needed. `.github/workflows/ci.yml` is a draft too
(module 16c); it does nothing until the project is pushed to GitHub. **Don't push it before you have fixed it.**
