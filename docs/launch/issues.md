# Draft: three small improvement issues

Not created on GitHub. They do not repeat the [first contributions](../../CONTRIBUTING.md#first-contributions).

## 1. docs: add a Spanish quickstart

The quickstart exists in English and Portuguese, and the Spanish README links the English one. Add
`docs/quickstart/README.es.md` and link the three to each other.

Done when: its code blocks are identical to the English ones and `README.es.md` links it.

## 2. test(examples): show an application that ignores extra fields

A client of an API often reads a few fields of a larger response. Add a small example that decodes a document with
extra fields using `unknown: .Ignore`, and shows that the default refuses the same document.

Done when: both outcomes are tests, and the error of the default names the extra field's path.

## 3. docs(examples): show indented JSON in the conversion example

`examples/convert` writes compact JSON. Add one call with `indent: 2` and its output to the program, the expected
output and the README.

Done when: `qa/transcode/run.sh` passes with the indented document in `expected-output.txt`.
