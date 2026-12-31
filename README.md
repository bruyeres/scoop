# scoop

[![Tests](https://github.com/bruyeres/scoop/actions/workflows/ci.yml/badge.svg)](https://github.com/bruyeres/scoop/actions/workflows/ci.yml) [![Excavator](https://github.com/bruyeres/scoop/actions/workflows/excavator.yml/badge.svg)](https://github.com/bruyeres/scoop/actions/workflows/excavator.yml)

Template bucket for [Scoop](https://scoop.sh), the Windows command-line installer.

## Manifests

| Manifest | Description |
| --- | --- |
| [crystaldiskinfo-aoi-edition](bucket/crystaldiskinfo-aoi-edition.json) | HDD/SSD health monitoring utility (Aoi Edition) |
| [foobar2000](bucket/foobar2000.json) | Advanced freeware audio player (portable mode) |
| [hatchzip](bucket/hatchzip.json) | Archive extractor that frees space as files are extracted (ZIP, 7z, RAR, tar) |
| [ladybird-nightly](bucket/ladybird-nightly.json) | Independent web browser with its own engine (ElRobaMichis' unofficial nightly builds) |
| [mcaselector](bucket/mcaselector.json) | Tool to select, export and delete chunks and regions of Minecraft worlds |
| [mkbrr](bucket/mkbrr.json) | Fast CLI tool to create, modify and inspect torrent files |
| [mkbrr-gui](bucket/mkbrr-gui.json) | Desktop GUI for mkbrr |
| [nyuu](bucket/nyuu.json) | Flexible Usenet binary posting tool |
| [opus-tools-chocobo1](bucket/opus-tools-chocobo1.json) | Opus encode/decode/info CLI tools (Chocobo1's unofficial builds) |
| [opus-tools-rarewares](bucket/opus-tools-rarewares.json) | Opus encode/decode/info CLI tools (RareWares builds, newer libopus) |
| [osp-tracker](bucket/osp-tracker.json) | Video analysis and modeling tool for physics |
| [parpar](bucket/parpar.json) | High performance PAR2 creation tool |
| [scxvid](bucket/scxvid.json) | Generates Xvid keyframe logs from Y4M video (standalone SCXvid) |
| [zed](bucket/zed.json) | High-performance code editor (with Explorer context menu entries) |

## How do I install these manifests?

```pwsh
scoop bucket add bruyeres https://github.com/bruyeres/scoop
scoop install bruyeres/<manifestname>
```
