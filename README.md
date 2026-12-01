# Night Depot

가로 화면으로 플레이하는 Godot 4.7 기반 2D 좀비 생존 예제다. 창고 야적장에 흩어진 배터리 5개를 모아 출구에 전력을 공급한 뒤 오른쪽의 초록색 출구로 탈출한다. 좀비는 순찰하다가 생존자가 가까워지면 추격한다. 체력 3칸을 모두 잃으면 게임이 끝난다.

## 실행과 조작

- Godot 프로젝트 관리자의 **Import**에서 `project.godot`을 가져온 뒤 **F5**를 누른다.
- Mac에서는 WASD 또는 방향키로 이동한다. 종료 화면에서 Enter, Space 또는 **Play again**으로 다시 시작한다.
- 터치 화면에서는 아무 곳이나 누른 뒤 원하는 방향으로 드래그한다. 손을 떼면 멈춘다.

## 프로젝트 구조

- `depot.gd`의 `BARRIERS`, `BATTERY_CELLS`, `PATROLS`에서 컨테이너, 배터리, 순찰 경로를 수정할 수 있다.
- `main.gd`는 이동, 추격, 체력, 탈출 조건을 처리한다.
- 게임은 `960 × 480`을 기준으로 하고 화면 크기에 맞춰 비율을 유지한다.

## iPhone 내보내기

Godot 에디터 버전과 동일한 Export Templates를 설치한 뒤 **Project → Export**에서 iOS 프리셋을 추가한다. Apple 개발 팀의 Team ID와 고유한 Bundle Identifier를 입력하고, 내보낸 Xcode 프로젝트에서 서명 팀과 기기를 선택한다.

[Godot iOS 내보내기 가이드](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_ios.html)

## 그래픽 에셋

내장 이미지 생성 도구로 만든 `assets/depot_surfaces.png`와 `assets/depot_sprites.png`를 사용한다. `depot_lighting.gdshader`는 창고 조명과 이동 방향을 따라가는 손전등 빛을 그린다.

<details>
<summary>이미지 생성 프롬프트</summary>

**Textures**

Asset type: a single 2×2 material atlas for a photorealistic top-down 2D shipping yard at night. Strict square canvas. Four edge-to-edge material swatches, each occupies exactly one quarter, with straight boundaries at half width and height; no gutters, frames, text, or marks identifying swatches. Upper left: weathered charcoal concrete/asphalt seen directly overhead, subtly uneven, fine grain and small stains, very few subtle cracks. Upper right: a rusty gray-green shipping container roof from directly overhead, long axis horizontal, real metal ribs running vertically, narrow dark edge seam. Lower left: a rusty faded red shipping container roof with same view and horizontal long axis. Lower right: a desaturated steel blue shipping container roof, same orientation. Close-up physically realistic material detail, soft neutral overhead exposure, no perspective distortion, no painted numbers or branding, no drop shadows, no baked dramatic lighting. All four surfaces should be separately usable as game textures.

**Sprites**

Asset type: one 2×2 sprite atlas, genuine transparent background, for a realistic orthographic top-down survival game. Square canvas, four equal cells, one isolated centered sprite in each cell with generous clear transparent padding (each fills about 65% of its cell). Top left: adult human survivor in charcoal field jacket with brown canvas backpack and small flashlight held forward, walking pose. Top right: undead adult in worn gray-green work clothes, pale gray skin and arms reaching forward, subtle distressed clothing, no gore. Both humanoids seen from an exactly overhead 90-degree camera with realistic proportions, heads and hands facing straight toward the TOP edge, so sprite rotates around its center in game; no ground or external shadows. Bottom left: a single small rectangular maintenance battery with worn ivory housing and brass terminals, straight overhead. Bottom right: overhead freight yard service door with a narrow inset grated center, industrial dark steel and worn old caution paint; no writing or bright lamp. Photorealistic game asset style, desaturated, soft neutral overhead light. No UI, outlines, labels, lettering, separators, checkerboard, uniform backdrop, floor, cast shadows, or watermark.

</details>
