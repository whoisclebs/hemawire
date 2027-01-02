# Changelog

## 0.1.0 (2027-01-02)


### Features

* add a decode option for duplicate keys ([#100](https://github.com/whoisclebs/hemawire/issues/100)) ([8532ae7](https://github.com/whoisclebs/hemawire/commit/8532ae790cb575df89673ad7e86f97ebff4c57891f9faf5153cf6620f917ffd8)), closes [#98](https://github.com/whoisclebs/hemawire/issues/98)
* add an encode option that writes NaN and infinity as null ([#110](https://github.com/whoisclebs/hemawire/issues/110)) ([81b7c74](https://github.com/whoisclebs/hemawire/commit/81b7c74b96c2b8c15dc3bc78fac6d6d79ff69d57d0c83e1b27ba28ee46899f40)), closes [#101](https://github.com/whoisclebs/hemawire/issues/101)
* add rename_all to name a whole derived model ([#109](https://github.com/whoisclebs/hemawire/issues/109)) ([85de415](https://github.com/whoisclebs/hemawire/commit/85de4151d7f1a5d28dfb411cc86f003a1006db2ad211c5028d04fe604c4d867d)), closes [#104](https://github.com/whoisclebs/hemawire/issues/104)
* **core:** add alias, default, skip and omit_none to derived models ([#85](https://github.com/whoisclebs/hemawire/issues/85)) ([81c0d6a](https://github.com/whoisclebs/hemawire/commit/81c0d6a4850c28cd89c56b2e8f3fb90798c14676fa8db58d5aadf33ef5cb6ac9)), closes [#28](https://github.com/whoisclebs/hemawire/issues/28)
* **core:** complete the shared model, error context and limits ([#64](https://github.com/whoisclebs/hemawire/issues/64)) ([1b10ffa](https://github.com/whoisclebs/hemawire/commit/1b10ffa417cc6e0ee029ee410f2970ede0994ccf63b28a49d1c322a69b2fe4d6)), closes [#10](https://github.com/whoisclebs/hemawire/issues/10)
* **core:** derive Model for structs with named fields ([#75](https://github.com/whoisclebs/hemawire/issues/75)) ([b72de49](https://github.com/whoisclebs/hemawire/commit/b72de49e5d109eb3df894d76b63d3c44def9bcdecaa5b8be1e835a74dab8543b)), closes [#19](https://github.com/whoisclebs/hemawire/issues/19)
* **core:** derive models for enums without data ([#91](https://github.com/whoisclebs/hemawire/issues/91)) ([86273c4](https://github.com/whoisclebs/hemawire/commit/86273c493687543bfb0655133712a4a5a92128a99f631d6bfffa34d7dd24300f)), closes [#36](https://github.com/whoisclebs/hemawire/issues/36)
* **core:** let a custom format name itself in errors ([#107](https://github.com/whoisclebs/hemawire/issues/107)) ([a4ecd45](https://github.com/whoisclebs/hemawire/commit/a4ecd45a8f9baff0c6dac9df2fc66798f75407d82d2941ba1d5a37a2f486699b)), closes [#102](https://github.com/whoisclebs/hemawire/issues/102)
* **core:** map scalars, lists, maps and optional values ([#68](https://github.com/whoisclebs/hemawire/issues/68)) ([3b8b84a](https://github.com/whoisclebs/hemawire/commit/3b8b84a79e474817d4bcbca1fb8f6b745f0e096f980350b605f3200c283273a9)), closes [#17](https://github.com/whoisclebs/hemawire/issues/17)
* **core:** normalize decimal numbers without losing digits ([#74](https://github.com/whoisclebs/hemawire/issues/74)) ([e4cbd85](https://github.com/whoisclebs/hemawire/commit/e4cbd85f6df39326f9c8f96db3d83a45225f2f662abed8f890988c4980018a45)), closes [#21](https://github.com/whoisclebs/hemawire/issues/21)
* **core:** read and validate struct schemas at compile time ([#63](https://github.com/whoisclebs/hemawire/issues/63)) ([ddaeb93](https://github.com/whoisclebs/hemawire/commit/ddaeb93b4ac90a917e6b2c499b405ce67dcdd10473515fcaec89d86545d8c858)), closes [#11](https://github.com/whoisclebs/hemawire/issues/11)
* **core:** report errors safely and apply limits the same way in both formats ([#81](https://github.com/whoisclebs/hemawire/issues/81)) ([0d93780](https://github.com/whoisclebs/hemawire/commit/0d937807c638e174acbb81cab0c8a4031f8c30bad12ffeb11dab7bd4d562b1e6)), closes [#27](https://github.com/whoisclebs/hemawire/issues/27)
* **examples:** convert between JSON and TOON without a model ([#92](https://github.com/whoisclebs/hemawire/issues/92)) ([b1ea8cb](https://github.com/whoisclebs/hemawire/commit/b1ea8cbc3baa843fb045554609b90bfdda71e04cc8112791a05dee6a4e663c52)), closes [#37](https://github.com/whoisclebs/hemawire/issues/37)
* **json:** add an option for indented output ([#108](https://github.com/whoisclebs/hemawire/issues/108)) ([4ecc012](https://github.com/whoisclebs/hemawire/commit/4ecc012d6014fd6916e9b78992b4820703f3ed444f77fe7b30a816092d7bea15)), closes [#103](https://github.com/whoisclebs/hemawire/issues/103)
* **json:** expose typed JSON encoding and decoding ([#71](https://github.com/whoisclebs/hemawire/issues/71)) ([6aeabfb](https://github.com/whoisclebs/hemawire/commit/6aeabfbe3a5c8a2ed96fbd5f65ab434e33918c9872e37ad3daab7333710089aa)), closes [#20](https://github.com/whoisclebs/hemawire/issues/20)
* **json:** read and write a single dynamic JSON document ([#69](https://github.com/whoisclebs/hemawire/issues/69)) ([148c172](https://github.com/whoisclebs/hemawire/commit/148c172df134c175c0119033489a102283932ca4cf1b9fc01d98945676c4675c)), closes [#16](https://github.com/whoisclebs/hemawire/issues/16)
* **json:** report line and column for errors from the model ([42078f4](https://github.com/whoisclebs/hemawire/commit/42078f4c678e07b742a54c60c2604b3d5922103b5205b6e676e80f41384cb423)), closes [#105](https://github.com/whoisclebs/hemawire/issues/105)
* **json:** report line and column for errors from the model ([#111](https://github.com/whoisclebs/hemawire/issues/111)) ([1a08fbd](https://github.com/whoisclebs/hemawire/commit/1a08fbdc49e9466cb6ade676f50cd434246e9b4dd09b1b600cd31049c2d0e925)), closes [#105](https://github.com/whoisclebs/hemawire/issues/105)
* **toon:** decode and encode typed values, and run the order flow end to end ([#79](https://github.com/whoisclebs/hemawire/issues/79)) ([0f8e70e](https://github.com/whoisclebs/hemawire/commit/0f8e70e7c1745bb7b7d2afe2987ae8f40fb7eae3f0b65bd575860c74aeb16695)), closes [#26](https://github.com/whoisclebs/hemawire/issues/26)
* **toon:** encode TOON strings, keys and primitive values ([#62](https://github.com/whoisclebs/hemawire/issues/62)) ([64cbac7](https://github.com/whoisclebs/hemawire/commit/64cbac7fb49d564545ffb0e5d67f65ab83aa1e6f45d2f4b75c315441616d4711)), closes [#12](https://github.com/whoisclebs/hemawire/issues/12)
* **toon:** prepare lines and read tokens with source positions ([#61](https://github.com/whoisclebs/hemawire/issues/61)) ([2fa3177](https://github.com/whoisclebs/hemawire/commit/2fa3177d3fe8d28a8198f60841af268bfc62c3939360b0f266875e69e3da0a5d)), closes [#13](https://github.com/whoisclebs/hemawire/issues/13)
* **toon:** read every TOON 4.4 array form in strict and permissive modes ([#86](https://github.com/whoisclebs/hemawire/issues/86)) ([1c91f47](https://github.com/whoisclebs/hemawire/commit/1c91f4702492e623258e2faa464d8f629aee7d4dc8f1e6e89d40a2fd457231e7))
* **toon:** read objects and simple table rows ([#76](https://github.com/whoisclebs/hemawire/issues/76)) ([e847507](https://github.com/whoisclebs/hemawire/commit/e847507a6710c72dd567c8fc42057b45946b398263d96194cd3ae973abd15293)), closes [#23](https://github.com/whoisclebs/hemawire/issues/23)
* **toon:** write objects and tables from a dynamic value ([#73](https://github.com/whoisclebs/hemawire/issues/73)) ([e121f0a](https://github.com/whoisclebs/hemawire/commit/e121f0a206d38e6a50265256cb79af4db8226df41ee7d99cd110add900c7eebe)), closes [#22](https://github.com/whoisclebs/hemawire/issues/22)


### Bug Fixes

* **toon:** expect canonical decimals from the document writer ([#77](https://github.com/whoisclebs/hemawire/issues/77)) ([a774101](https://github.com/whoisclebs/hemawire/commit/a774101fcd37336366b0e93df28beddc82ef1b86c438d646c25f94efdeb31ed4)), closes [#21](https://github.com/whoisclebs/hemawire/issues/21)
* **toon:** refuse an indent of 0 when writing, and pin each output form ([#83](https://github.com/whoisclebs/hemawire/issues/83)) ([fd02f83](https://github.com/whoisclebs/hemawire/commit/fd02f8349ff97bab528caf72367403e3ed885415a0c2427f21969ae09930a23b)), closes [#29](https://github.com/whoisclebs/hemawire/issues/29)


### Performance Improvements

* make typed JSON decode and encode faster ([#115](https://github.com/whoisclebs/hemawire/issues/115)) ([0074bf9](https://github.com/whoisclebs/hemawire/commit/0074bf9b721088fe22be5baae6420eca739eeba3faff73534063bc6cfeeeb0cd))
* **toon:** move parsed values into their parent instead of copying ([#95](https://github.com/whoisclebs/hemawire/issues/95)) ([065fcab](https://github.com/whoisclebs/hemawire/commit/065fcaba412674724f4e1740f442bc824751f800a84c2f29e3892fd1966d4eb5)), closes [#93](https://github.com/whoisclebs/hemawire/issues/93)

Release Please writes this file from Conventional Commits. A breaking change includes a migration example in the
commit's `BREAKING CHANGE` footer.
