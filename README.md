# QuickFramer

A macOS Quick Action that puts a clean white frame around your photos, with the camera, lens and exposure printed underneath.
Select photos in Finder, right-click, tick what to print, and you're done. It also works from the command line.

![DDoee the cat, framed with the default fields](docs/sample-ddoee.jpg)

- **Full resolution, or the size you need.** Keep the original size, or scale the whole result to 1K–4K on the long edge. Nothing is cropped. EXIF, XMP and the colour profile are kept, and the orientation is applied.
- **You choose what to print.** Camera, lens, focal length, aperture, shutter speed, ISO and date taken. Your choice is remembered.
- **One photo, many photos or whole folders.** Results are JPEGs (quality 95) in a `framed` folder next to each photo. Nothing is ever overwritten.
- **No dependencies.** One small native Swift binary that uses only macOS frameworks.

[한국어 설명은 아래에 있어요.](#한국어)

## What it prints

| Field | Example | Line | On by default |
|---|---|---|---|
| `camera` | Sony α7 V | 1 | ✓ |
| `lens` | FE 100mm F2.8 Macro GM OSS | 1 | ✓ |
| `focal` | 100mm | 2 | ✓ |
| `aperture` | f/8 | 2 | ✓ |
| `shutter` | 1/250s | 2 | |
| `iso` | ISO 200 | 2 | ✓ |
| `date` | 2026.10.21 | 2 | |

With the defaults, the bottom of the frame reads:

```
                    Sony α7 V  |  FE 100mm F2.8 Macro GM OSS
                                     100mm   f/8   ISO 200
```

Fields the photo doesn't have are left out. If nothing is ticked, you get the frame without text.

Every field, plus the 1px outline:

![A flower, framed with every field and the outline](docs/sample-flower-outline.jpg)

## Size and outline

| Size | Long edge of the result |
|---|---|
| Original | the photo's own size plus the frame (default) |
| 1K | 1024 px |
| 2K | 2048 px |
| 3K | 3072 px |
| 4K | 4096 px |

The size is for the whole framed image, not just the photo. A photo that is already smaller is never enlarged.
The **outline** option draws a 1-pixel light grey line around the very edge, so the white frame stays visible on a white page.

## Requirements

- macOS 13 Ventura or later (Apple silicon or Intel)
- To build it yourself: Xcode 15 or later, or the Command Line Tools with Swift 5.9 or later

## Install

### Homebrew

```bash
brew install kimjj81/tap/quickframer
```

```bash
quickframer install-quick-action
```

To upgrade later, run both again, with `brew upgrade quickframer` instead of `brew install`.

### From source

```bash
git clone https://github.com/studiojin-dev/QuickFramer.git && cd QuickFramer
```

```bash
make install PREFIX=/usr/local && quickframer install-quick-action
```

## Finder Quick Action

`quickframer install-quick-action` puts `QuickFramer.workflow` in `~/Library/Services`.

1. Select one or more photos, or a folder, in Finder.
2. Right-click and choose **Quick Actions → Add EXIF Frame (QuickFramer)**.
3. Tick what to print. Each checkbox shows the value from your first photo, and a preview shows the caption.
4. Pick a size and whether to draw the outline. All of these are remembered for next time.
5. Click **Make**. The results are selected in Finder when they're ready.

<img src="docs/dialog.png" width="360" alt="The QuickFramer window: field checkboxes with values from the photo, a caption preview, a size menu and the outline option">

If the item doesn't appear, turn it on in **System Settings → General → Login Items & Extensions → Finder**. On older macOS it's under **Extensions → Finder**.

To remove it:

```bash
quickframer uninstall-quick-action
```

## Command line

```bash
quickframer DSC0001.jpg DSC0002.jpg
```

```bash
quickframer --fields camera,lens,shutter,date ~/Pictures/trip
```

```bash
quickframer --size 2k --outline *.jpg
```

| Option | |
|---|---|
| `-f, --fields LIST` | what to print, comma-separated (see the table above). Default: your last choice in the window |
| `-s, --size SIZE` | `original`, `1k`, `2k`, `3k` or `4k` (long edge 1024–4096 px). Default: your last choice |
| `--outline`, `--no-outline` | draw a 1px grey line around the edge, or not. Default: your last choice, at first off |
| `-o, --output DIR` | write every result to DIR instead of `framed/` next to each photo |
| `--ask` | choose the fields in a window (the Quick Action uses this) |
| `--reveal` | select the results in Finder |
| `--version`, `-h` | version, help |

`quickframer fields` lists the fields and which ones are on, and the saved size and outline.

Each result is printed as `path<TAB>caption`. When a name is taken, the next run writes `name-2.jpg`, `name-3.jpg` and so on.

## Details

- **Input:** JPEG, HEIC/HEIF, PNG, TIFF and WebP. A folder means the photos directly inside it, not its subfolders.
- **Layout:** all sizes are fractions of the photo's short side. The border is 3.5% on the top, left and right, and the band at the bottom is 12%. Camera and lens go on the first line in Helvetica Neue Medium and the rest on a grey second line, both right-aligned with the photo.
- **Camera names:** well-known Sony model codes are printed by name (`ILCE-7M5` → `Sony α7 V`). Other cameras print as their EXIF make and model. Additions to the list in [`Exif.swift`](Sources/quickframer/Exif.swift) are welcome.
- **Edited copies:** a file named `name_.jpeg` that lost its EXIF in an editor borrows it from `name.jpg` in the same folder.
- **Privacy:** the metadata is copied as-is, **including GPS location**. Remove it before sharing if you don't want it published.

## Build and test

```bash
swift build -c release
```

```bash
.build/release/quickframer --fields camera,iso path/to/photo.jpg
```

`make install`, `make uninstall` and `make clean` are also available. The Homebrew formula lives in [`packaging/homebrew`](packaging/homebrew/quickframer.rb).

---

## 한국어

사진에 흰 테두리를 두르고, 아래에 카메라·렌즈·촬영 정보를 넣어 주는 macOS 빠른 동작이에요. Finder에서 사진을 고르고 오른쪽 클릭 한 번이면 돼요.

- 사진은 **원본 해상도 그대로** 두거나, 긴 변 기준 **1K·2K·3K·4K**(1024~4096px)로 줄일 수 있어요. 자르지 않고, EXIF·XMP·색 프로필도 그대로 남아요.
- 흰 프레임이 흰 배경에 묻히지 않게 **가장 바깥에 1px 회색 테두리**를 넣을 수 있어요.
- **넣을 정보를 고를 수 있어요.** 카메라, 렌즈, 초점거리, 조리개, 셔터 속도, ISO, 촬영 날짜 중에서 고르고, 고른 설정은 다음에도 기억해요. 처음에는 카메라·렌즈·초점거리·조리개·ISO가 켜져 있어요.
- **사진 한 장, 여러 장, 폴더째로** 할 수 있어요. 결과는 사진 옆 `framed` 폴더에 JPEG로 저장되고, 있던 파일은 덮어쓰지 않아요.

### 설치

```bash
brew install kimjj81/tap/quickframer
```

```bash
quickframer install-quick-action
```

### 사용법

1. Finder에서 사진이나 폴더를 고르세요.
2. **오른쪽 클릭 → 빠른 동작 → EXIF 프레임 넣기 (QuickFramer)** 를 누르세요.
3. 넣을 정보에 체크하세요. 첫 사진의 값과 미리보기가 같이 보여요.
4. 크기와 1px 테두리 여부를 고르세요. 고른 설정은 모두 다음에도 기억해요.
5. **만들기**를 누르면, 다 만든 뒤 Finder에서 결과 파일이 선택돼요.

메뉴에 안 보이면 **시스템 설정 → 일반 → 로그인 항목 및 확장 프로그램 → Finder** 에서 켜 주세요.

GPS 위치 정보도 원본 그대로 남으니, 공개하고 싶지 않으면 공유하기 전에 지워 주세요.

## License

[MIT](LICENSE)
