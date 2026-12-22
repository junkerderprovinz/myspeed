# MySpeed

[MySpeed](https://github.com/gnmyt/MySpeed) runs speed tests on a schedule and keeps the results. This image runs the unchanged code of MySpeed 1.0.9 on a current base.

The official 1.0.9 image dates from May 2024 and runs Alpine 3.19 with Node.js 18, neither of which gets security fixes any more. Here the same app runs on a current Alpine and Node.js 24, with its npm packages brought up to date. The image is rebuilt every week.

## Moving over

Change the image to `junkerderprovinz/myspeed:latest` and keep everything else. Settings and results stay in `/myspeed/data`.

```sh
docker run -d --name myspeed -p 5216:5216 \
  -v /mnt/user/appdata/myspeed:/myspeed/data \
  --restart unless-stopped junkerderprovinz/myspeed:latest
```

## What is different

- `bcrypt` is version 6 instead of 5, and `tar` is version 8. Both replace releases that get no more fixes.
- npm and yarn are not in the image, because MySpeed never calls them.
- `decompress`, which unpacks the speed test programs MySpeed downloads, has open advisories and no fixed release.

Questions about MySpeed itself belong in [its own repository](https://github.com/gnmyt/MySpeed/issues), questions about this image in the [issues here](https://github.com/junkerderprovinz/myspeed/issues).

MySpeed is MIT licensed, © Mathias Wagner. The packaging in this repository is AGPL-3.0-only.
