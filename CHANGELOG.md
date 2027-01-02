# Changelog

## [0.10.0](https://github.com/spudossity/infra/compare/v0.9.0...v0.10.0) (2027-01-02)


### Features

* **agent-chat-secrets:** generate agent-chat secrets in dev Key Vault ([#117](https://github.com/spudossity/infra/issues/117)) ([701b491](https://github.com/spudossity/infra/commit/701b49184a23a6416a733a8f4815728befa19c3f))
* **dev:** add agents-ip unit with second static public IP ([#115](https://github.com/spudossity/infra/issues/115)) ([94fd1e4](https://github.com/spudossity/infra/commit/94fd1e4145d07a31cc420431632acf39b5ecd7e0)), refs [#114](https://github.com/spudossity/infra/issues/114)


### Bug Fixes

* **key-vault:** remove temporary deploy identity Secrets Officer role ([#119](https://github.com/spudossity/infra/issues/119)) ([f0a3681](https://github.com/spudossity/infra/commit/f0a36813bc06f61fa15691ad7a2bd3edfafa5b67))

## [0.9.0](https://github.com/spudossity/infra/compare/v0.8.0...v0.9.0) (2027-01-01)


### Features

* **games-identity:** add GitHub OIDC identity for games image pushes ([#110](https://github.com/spudossity/infra/issues/110)) ([c8c294f](https://github.com/spudossity/infra/commit/c8c294f9a6befb00fa3223a8f32fa96c08745574)), refs [#109](https://github.com/spudossity/infra/issues/109)

## [0.8.0](https://github.com/spudossity/infra/compare/v0.7.3...v0.8.0) (2027-01-01)


### Features

* **ingress-ip:** static ingress public IP, DNS label, role assignment ([#107](https://github.com/spudossity/infra/issues/107)) ([cc06f70](https://github.com/spudossity/infra/commit/cc06f70ec2a5f6437cadad5f0b6aa4b956efe442))

## [0.7.3](https://github.com/spudossity/infra/compare/v0.7.2...v0.7.3) (2027-01-01)


### Bug Fixes

* **grafana-alerting:** set query_type on Loki rule data ([#103](https://github.com/spudossity/infra/issues/103)) ([be7a59b](https://github.com/spudossity/infra/commit/be7a59b0577ed4ab9f3e07f9c69eae17d0b9da64)), refs [#89](https://github.com/spudossity/infra/issues/89)

## [0.7.2](https://github.com/spudossity/infra/compare/v0.7.1...v0.7.2) (2026-12-31)


### Bug Fixes

* **grafana-dashboards:** Temporal SDK metrics for completion panels; real 0 for Pending/Failed ([#100](https://github.com/spudossity/infra/issues/100)) ([a65911c](https://github.com/spudossity/infra/commit/a65911cf80b2364baa3ee6ba783feec19da5e69d))

## [0.7.1](https://github.com/spudossity/infra/compare/v0.7.0...v0.7.1) (2026-12-31)


### Bug Fixes

* **grafana-dashboards:** fix pod-phase, container-ready and Temporal panel queries ([#93](https://github.com/spudossity/infra/issues/93)) ([6456c4b](https://github.com/spudossity/infra/commit/6456c4b1261ff9b0cb51d3d37b7805c31ad85d1b))

## [0.7.0](https://github.com/spudossity/infra/compare/v0.6.0...v0.7.0) (2026-12-31)


### Features

* **grafana:** Cloud dashboards as code in modules/grafana-dashboards ([#88](https://github.com/spudossity/infra/issues/88)) ([0768509](https://github.com/spudossity/infra/commit/0768509cf687ab4f2c48d797e3d6110991ef2348))

## [0.6.0](https://github.com/spudossity/infra/compare/v0.5.0...v0.6.0) (2026-12-31)


### Features

* **grafana-alerting:** add StewardScheduleOverdue alert ([#85](https://github.com/spudossity/infra/issues/85)) ([e09f1e4](https://github.com/spudossity/infra/commit/e09f1e49885a2039fa0b9dce6f6ca5e21c70cd49))


### Bug Fixes

* **grafana-alerting:** send instant as a boolean and surface eval errors ([#78](https://github.com/spudossity/infra/issues/78)) ([85be8f4](https://github.com/spudossity/infra/commit/85be8f4e65020135400b13b0bc2d33ba592e1e53)), refs [#77](https://github.com/spudossity/infra/issues/77)

## [0.5.0](https://github.com/spudossity/infra/compare/v0.4.0...v0.5.0) (2026-12-24)


### Features

* **grafana-cloud:** alerting as code, rules paused ([#71](https://github.com/spudossity/infra/issues/71)) ([721cc89](https://github.com/spudossity/infra/commit/721cc89009358e83f92599b385554bf5d9c2545b))
* **grafana-cloud:** unpause Cloud alert rules (cutover step 1) ([#75](https://github.com/spudossity/infra/issues/75)) ([8b0b8e0](https://github.com/spudossity/infra/commit/8b0b8e03043670de10b9fd0a870e71f6eece41ed))


### Bug Fixes

* **aks:** pin default_node_pool upgrade_settings to live values ([#62](https://github.com/spudossity/infra/issues/62)) ([06cbddb](https://github.com/spudossity/infra/commit/06cbddb1b053b94373b5ec3e39375fb461a45f91))
* **dev:** grant deploy identity Key Vault Secrets User on kv-spudossity-dev ([#59](https://github.com/spudossity/infra/issues/59)) ([837b4a0](https://github.com/spudossity/infra/commit/837b4a0212316085cac6482c3fbc9b5aa16269e9)), refs [#58](https://github.com/spudossity/infra/issues/58)
* **grafana-cloud:** pass stack URL as input and grant dev deploy identity read on shared KV ([#73](https://github.com/spudossity/infra/issues/73)) ([0723255](https://github.com/spudossity/infra/commit/0723255be15bcf0c7a938f82152d43a1a336815d))

## [0.4.0](https://github.com/spudossity/infra/compare/v0.3.0...v0.4.0) (2026-12-22)


### Features

* add live/shared stack and single shared ACR crspudossity ([#11](https://github.com/spudossity/infra/issues/11)) ([5ea8521](https://github.com/spudossity/infra/commit/5ea852195f9901f95ab6a8d772709991a19423fa))
* **aks:** add AKS module and live/dev/aks unit ([#28](https://github.com/spudossity/infra/issues/28)) ([b435aa3](https://github.com/spudossity/infra/commit/b435aa3ada9487b4c617786f60c19929166e43a8))
* **aks:** enforce Entra RBAC and disable local accounts ([#40](https://github.com/spudossity/infra/issues/40)) ([97bc7e0](https://github.com/spudossity/infra/commit/97bc7e0789145b664a45062ffd18968baf9d4237)), refs [#38](https://github.com/spudossity/infra/issues/38)
* **container-registry:** add data importer RBAC input ([#37](https://github.com/spudossity/infra/issues/37)) ([1a2c9dd](https://github.com/spudossity/infra/commit/1a2c9dd29ee54d944c3039039107cd71e8712a60)), refs [#33](https://github.com/spudossity/infra/issues/33)
* enable single-unit destroy in deploy-dev workflow ([#13](https://github.com/spudossity/infra/issues/13)) ([82f592b](https://github.com/spudossity/infra/commit/82f592bb0b9a5591395edc5ea4012a73287fe164))
* **key-vault:** add shared/dev Key Vaults and ESO workload identities ([#43](https://github.com/spudossity/infra/issues/43)) ([1729b2e](https://github.com/spudossity/infra/commit/1729b2e1fe5604665ed405ea34dfe72ac88f3907)), refs [#42](https://github.com/spudossity/infra/issues/42)
* resolve per-env state backend from env.hcl ([#23](https://github.com/spudossity/infra/issues/23)) ([444686d](https://github.com/spudossity/infra/commit/444686d75712f39f73b3c4c488be6399e55524c5))
* scale dev AKS to 3x Standard_D2s_v5 with 110 max pods ([#32](https://github.com/spudossity/infra/issues/32)) ([aa08f7e](https://github.com/spudossity/infra/commit/aa08f7ee318336b0659391ee3bf065816a5e3c99))
* **workload-identity:** add agent-framework GitHub OIDC identity with AcrPush ([#49](https://github.com/spudossity/infra/issues/49)) ([#50](https://github.com/spudossity/infra/issues/50)) ([d5e2c05](https://github.com/spudossity/infra/commit/d5e2c05398a7b28a8ae1656a75a13d19d4b245ee))
* **workload-identity:** add Renovate identity with AcrPull on crspudossity ([#48](https://github.com/spudossity/infra/issues/48)) ([4ba0125](https://github.com/spudossity/infra/commit/4ba01250e45c4d33f877d55472b3965cd4d2da23)), refs [#47](https://github.com/spudossity/infra/issues/47)


### Bug Fixes

* **agent-framework-identity:** include org/repo IDs in GitHub OIDC federated_subject ([#55](https://github.com/spudossity/infra/issues/55)) ([7aad446](https://github.com/spudossity/infra/commit/7aad446f374b8e20633b6008c97438a0259bd7a3)), refs [#54](https://github.com/spudossity/infra/issues/54)
* **aks:** pin AKS outbound public IP to explicit zones ([#30](https://github.com/spudossity/infra/issues/30)) ([a6c491c](https://github.com/spudossity/infra/commit/a6c491cfc3b67a3bda4cf627ac3a20a9f12cade1))
* **ci:** pass explicit Azure OIDC secrets instead of secrets: inherit ([#21](https://github.com/spudossity/infra/issues/21)) ([4185618](https://github.com/spudossity/infra/commit/418561802bebfa23541a0331eb96ea796180a299))
* **key-vault:** stop forcing role assignment principal type ([#45](https://github.com/spudossity/infra/issues/45)) ([350fc97](https://github.com/spudossity/infra/commit/350fc9752ea8ab0807f1e4981b586b3a875f3b14)), refs [#44](https://github.com/spudossity/infra/issues/44)

## [0.3.0](https://github.com/spudossity/infra/compare/v0.2.0...v0.3.0) (2026-12-21)


### Features

* add container-registry module and multi-env terragrunt pattern ([#8](https://github.com/spudossity/infra/issues/8)) ([990a707](https://github.com/spudossity/infra/commit/990a70777cb3d6b9ce0e905f2917894d9a589918))

## [0.2.0](https://github.com/spudossity/infra/compare/v0.1.0...v0.2.0) (2026-12-18)


### Features

* **release:** wire reusable release-please SemVer workflow ([#4](https://github.com/spudossity/infra/issues/4)) ([d8806b8](https://github.com/spudossity/infra/commit/d8806b83ff9cd188de26154e55d6070f23e4326b))
