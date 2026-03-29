# Jekyll Tutorial (for WordPress veterans)

## Table of Contents

1. [WordPress vs Jekyll — mental model](#1-wordpress-vs-jekyll--mental-model)
2. [Project structure explained](#2-project-structure-explained)
3. [Running Jekyll with Podman](#3-running-jekyll-with-podman)
4. [Configuration: `_config.yml`](#4-configuration-_configyml)
5. [Layouts and includes (themes in WP terms)](#5-layouts-and-includes)
6. [Writing blog posts](#6-writing-blog-posts)
7. [Creating static pages](#7-creating-static-pages)
8. [RSS feed](#8-rss-feed)
9. [Common Liquid template tricks](#9-common-liquid-template-tricks)
10. [Next steps](#10-next-steps)

---

## 1. WordPress vs Jekyll — mental model

| WordPress concept | Jekyll equivalent |
|---|---|
| MySQL database | Markdown files + YAML front matter |
| PHP theme files | Liquid templates in `_layouts/` and `_includes/` |
| `header.php` / `footer.php` | Files in `_includes/` |
| `single.php`, `page.php` | Files in `_layouts/` |
| Posts (in DB) | Markdown files in `_posts/` |
| Pages (in DB) | Markdown files in the root or any directory |
| `wp-content/uploads/` | `assets/` (or any directory you choose) |
| Plugins | Gems (Ruby packages), or just Liquid/HTML |
| `functions.php` | `_config.yml` + custom plugins in `_plugins/` |
| WP admin dashboard | Your text editor + terminal |
| Live server (Apache/Nginx + PHP + MySQL) | Static HTML files served by *any* web server |

**The key insight**: Jekyll takes your source files (Markdown, Liquid templates, YAML
config) and *generates* a complete static HTML site into a `_site/` directory. There is
no database, no server-side processing at runtime. You edit files, run Jekyll, and
deploy the resulting HTML.

---

## 2. Project structure explained

```
jekyll-test/
├── _config.yml          # Site-wide settings (like wp-config.php + Settings panel)
├── _layouts/            # Page templates (like WP theme template files)
│   ├── default.html     # Base template (like WP's index.php)
│   ├── page.html        # Static page template
│   └── post.html        # Blog post template (like single.php)
├── _includes/           # Reusable partials (like WP's get_template_part())
│   ├── header.html
│   └── footer.html
├── _posts/              # Blog posts — filenames MUST follow YYYY-MM-DD-title.md
│   ├── 2026-03-25-hello-world.md
│   └── 2026-03-28-second-post.md
├── assets/              # Static files (CSS, JS, images)
│   └── css/
│       └── style.css
├── about.md             # A static page (→ /about/)
├── blog.html            # Blog listing page (like WP's blog archive)
├── index.html           # Home page
├── feed.xml             # RSS feed template
├── Gemfile              # Ruby dependencies (like composer.json in PHP)
└── _site/               # OUTPUT — generated static site (like /var/www/html)
```

**Important naming rules:**
- Posts in `_posts/` **must** be named `YYYY-MM-DD-title.md` — Jekyll uses the date
  from the filename.
- Files/directories starting with `_` are source-only and **not** copied to `_site/`.
- Everything else is copied to `_site/` (and processed if it has YAML front matter).

---

## 3. Running Jekyll with Podman

### First-time setup

```bash
# Pull the image
podman pull docker.io/oorabona/jekyll

# Navigate to your project
cd ~/Git/jekyll-test
```

### Build the site

```bash
podman run --rm \
  -v "$(pwd):/srv/jekyll:Z" \
  docker.io/oorabona/jekyll \
  jekyll build
```

This generates the site into `_site/`.

### Live development server (with auto-reload)

```bash
podman run --rm \
  -v "$(pwd):/srv/jekyll:Z" \
  -p 4000:4000 \
  docker.io/oorabona/jekyll \
  jekyll serve --host 0.0.0.0
```

Then open **http://localhost:4000** in your browser.

Jekyll watches for file changes and rebuilds automatically — similar to WordPress's
live editing, but you're editing files in your text editor instead of a web dashboard.

> **Note on `:Z`**: The `:Z` suffix on the volume mount is important for Podman with
> SELinux. It relabels the content so the container can access it. If you're not using
> SELinux, you can omit it.

### Tip: create a helper script

Save this as `serve.sh` in your project root:

```bash
#!/bin/bash
podman run --rm \
  -v "$(pwd):/srv/jekyll:Z" \
  -p 4000:4000 \
  docker.io/oorabona/jekyll \
  jekyll serve --host 0.0.0.0 --watch --force_polling
```

The `--force_polling` flag ensures file-change detection works reliably inside a
container (inotify doesn't always cross the container boundary).

---

## 4. Configuration: `_config.yml`

This is your site's central configuration — think of it as a combination of
`wp-config.php` and the WordPress admin "Settings" panel.

```yaml
title: "My Site"
description: "A personal blog and portfolio"
url: "https://example.com"      # Your production URL
baseurl: ""                      # Subpath, e.g. "/blog" if hosted at example.com/blog

permalink: /:year/:month/:day/:title/   # URL structure (like WP permalink settings)
```

**Permalink styles** (just like WordPress Settings > Permalinks):

| Style | Pattern | Example URL |
|---|---|---|
| Date | `/:year/:month/:day/:title/` | `/2026/03/25/hello-world/` |
| Pretty | `/:title/` | `/hello-world/` |
| None | `/:categories/:title.html` | `/hello-world.html` |

The `_config.yml` in this PoC has comments explaining each option.

> **Gotcha**: Changes to `_config.yml` require restarting `jekyll serve`. It's the one
> file that isn't auto-reloaded.

---

## 5. Layouts and includes

### Layouts (`_layouts/`)

Layouts are **template wrappers** — think of them like WordPress theme template files.
They use the Liquid templating language (similar to Twig if you've used that in PHP).

**`_layouts/default.html`** — the base template:

```html
<!DOCTYPE html>
<html>
<head>
  <title>{{ page.title }} | {{ site.title }}</title>
</head>
<body>
  {% include header.html %}
  <main>
    {{ content }}
  </main>
  {% include footer.html %}
</body>
</html>
```

Key Liquid syntax:
- `{{ variable }}` — output a value (like `<?php echo $var; ?>`)
- `{% tag %}` — logic: if/else, for loops, includes (like `<?php if (...): ?>`)
- `{{ content }}` — where the page/post body gets injected (like `the_content()` in WP)

**Layout inheritance** works like WP's template hierarchy:

```
default.html          ← base layout (HTML skeleton)
  ├── page.html       ← wraps default, adds page-specific markup
  └── post.html       ← wraps default, adds post date/author/etc.
```

A layout specifies its parent in its front matter:

```yaml
---
layout: default
---
<article>
  <h1>{{ page.title }}</h1>
  {{ content }}
</article>
```

### Includes (`_includes/`)

These are reusable partials — exactly like `get_template_part('header')` in WordPress.

```liquid
{% include header.html %}
{% include footer.html %}
```

You can pass variables to includes:

```liquid
{% include alert.html message="Hello!" type="info" %}
```

And access them inside the include with `{{ include.message }}`.

---

## 6. Writing blog posts

Create a file in `_posts/` with the naming convention `YYYY-MM-DD-title.md`:

```markdown
---
layout: post
title: "My First Post"
date: 2026-03-25
categories: [general]
tags: [hello, jekyll]
---

This is the content of my post. Write in **Markdown** — Jekyll converts it to HTML.

## A subheading

You can use all standard Markdown:
- Lists
- [Links](https://example.com)
- `inline code`
- Images: ![Alt text](/assets/images/photo.jpg)
```

**The front matter** (the YAML between `---` lines) is like the meta boxes in the
WordPress post editor:

| Front matter field | WordPress equivalent |
|---|---|
| `layout: post` | Template dropdown |
| `title:` | Post title field |
| `date:` | Publish date |
| `categories:` | Categories |
| `tags:` | Tags |
| `published: false` | Draft status |

### Drafts

You have two options for drafts:
1. Add `published: false` to the front matter
2. Put the file in `_drafts/` (without date prefix) and run `jekyll serve --drafts`

---

## 7. Creating static pages

Static pages are just Markdown (or HTML) files with front matter. They can live
anywhere outside `_posts/`.

**`about.md`** in the project root becomes `/about/`:

```markdown
---
layout: page
title: "About Me"
permalink: /about/
---

Hello! I'm a web developer exploring static site generators.
```

The `permalink` field lets you control the URL — just like editing a page's slug in
WordPress.

**Subdirectory pages** work too: `projects/index.md` → `/projects/`.

---

## 8. RSS feed

In WordPress, RSS just works out of the box at `/feed/`. In Jekyll, you create it
yourself — but it's straightforward.

The `feed.xml` in this project uses Liquid to iterate over posts and generate valid
RSS XML. The key parts:

```xml
{% for post in site.posts limit:20 %}
<item>
  <title>{{ post.title | xml_escape }}</title>
  <link>{{ post.url | prepend: site.url }}</link>
  <pubDate>{{ post.date | date_to_rfc822 }}</pubDate>
  <description>{{ post.content | xml_escape }}</description>
</item>
{% endfor %}
```

Filters like `xml_escape` and `date_to_rfc822` handle the encoding — similar to
`esc_xml()` in WordPress.

The feed URL will be: **http://localhost:4000/feed.xml**

> **Alternative**: The `jekyll-feed` gem can auto-generate this for you (like a WP
> plugin). Add `gem "jekyll-feed"` to your Gemfile and `- jekyll-feed` to the plugins
> list in `_config.yml`. But doing it manually (as in this PoC) helps you understand
> how Jekyll works.

---

## 9. Common Liquid template tricks

### Listing posts (like WP's `The Loop`)

```liquid
{% for post in site.posts %}
  <h2><a href="{{ post.url }}">{{ post.title }}</a></h2>
  <p>{{ post.excerpt }}</p>
{% endfor %}
```

This is Jekyll's equivalent of WordPress's famous Loop:
```php
<?php while (have_posts()) : the_post(); ?>
```

### Conditionals

```liquid
{% if page.title == "Home" %}
  <h1>Welcome!</h1>
{% endif %}
```

### Site-wide variables

Anything you put in `_config.yml` is accessible via `site.*`:

```liquid
<footer>&copy; {{ site.author.name }}</footer>
```

### Data files

Need structured data (like ACF fields or custom options)? Put YAML/JSON/CSV files in
`_data/`:

```yaml
# _data/navigation.yml
- title: Home
  url: /
- title: Blog
  url: /blog/
- title: About
  url: /about/
```

Access it in templates:

```liquid
{% for item in site.data.navigation %}
  <a href="{{ item.url }}">{{ item.title }}</a>
{% endfor %}
```

---

## 10. Next steps

Once you're comfortable with the basics:

1. **Custom domains**: Set `url` in `_config.yml` and deploy the `_site/` folder to
   any web server or static hosting (GitHub Pages, Netlify, Cloudflare Pages).

2. **Themes**: Jekyll has a gem-based theme system. Browse themes at
   https://jekyllrb.com/docs/themes/ — or just build your own CSS (you're already
   doing it with `assets/css/style.css`).

3. **Collections**: Like Custom Post Types in WordPress. Define them in `_config.yml`
   to create new content types (portfolios, recipes, projects, etc.).

4. **Pagination**: Add `gem "jekyll-paginate"` and configure in `_config.yml`.

5. **Search**: Since there's no database, search is typically done client-side with
   JavaScript (like Lunr.js) or via external services.

6. **Comments**: No built-in comments (no database!). Options include Disqus,
   utterances (GitHub-based), or Staticman.

---

## Quick reference: common commands

```bash
# Build the site (output to _site/)
podman run --rm -v "$(pwd):/srv/jekyll:Z" docker.io/oorabona/jekyll jekyll build

# Serve locally with live reload
podman run --rm -v "$(pwd):/srv/jekyll:Z" -p 4000:4000 \
  docker.io/oorabona/jekyll jekyll serve --host 0.0.0.0

# Build including drafts
podman run --rm -v "$(pwd):/srv/jekyll:Z" docker.io/oorabona/jekyll jekyll build --drafts

# Build for production (with JEKYLL_ENV)
podman run --rm -v "$(pwd):/srv/jekyll:Z" -e JEKYLL_ENV=production \
  docker.io/oorabona/jekyll jekyll build
```
