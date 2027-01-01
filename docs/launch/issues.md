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

## 3. test(examples): check the custom format README against its tests

`examples/custom_format/README.md` says errors from that format report `value`. Pin the full `error.report()` line
in `lines_tests.blood` and quote it in the README.

Done when: the test fails if the wording of the report changes.
