# Gravel Runs

Gravel Runs is a post-apocalyptic, soft sci-fi, coming-of-age story about a
dog. This repository contains the story and the Jekyll site that publishes it
at <https://lunardog.github.io/gravel/>.

## Repository layout

- `chapters/` contains the story's chapter pages.
- `_posts/` is for blog posts announcing finished chapters.
- `notes/characters/` contains character pages, and `notes/outline.md` is the
  published outline. Other planning notes are excluded from the site build.
- `_layouts/` and `_includes/` contain the page layouts and reusable templates.
- `_plugins/` contains plugins that build the chapter list and count chapter
  words.
- `css/` and `img/` contain site styles and images.
- `_config.yml` contains the Jekyll site configuration.

## Run locally

The site uses Jekyll 4.4 and Ruby 3.3 or later. Install the dependencies and
start the local server with:

```sh
bundle install
bundle exec jekyll serve
```

Jekyll serves the site at <http://localhost:4000/gravel/>. To build the
production site into `_site/`, run:

```sh
bundle exec jekyll build
```

The GitHub Pages workflow builds the site and deploys the contents of `_site/`.
