---
layout: post
title: "Markdown Tips for Jekyll"
date: 2026-03-28
categories: [tutorials]
tags: [markdown, writing]
---

One of the best things about Jekyll is writing in Markdown instead of fighting with
a WYSIWYG editor. Here's a quick reference of what you can do.

## Text formatting

You can write **bold**, *italic*, and `inline code` easily.

## Links and images

- [Link to Jekyll docs](https://jekyllrb.com/docs/)
- Images: `![Alt text](/assets/images/example.jpg)`

## Code blocks

Jekyll uses kramdown by default, which supports fenced code blocks:

```python
def hello():
    print("Hello from Jekyll!")
```

## Lists

Unordered:
- Item one
- Item two
- Item three

Ordered:
1. First thing
2. Second thing
3. Third thing

## Blockquotes

> "The best way to predict the future is to create it."
> — Peter Drucker

## Tables

| Feature | WordPress | Jekyll |
|---|---|---|
| Database | Yes (MySQL) | No |
| Language | PHP | Ruby + Liquid |
| Hosting | Requires PHP server | Any static host |
| Content format | HTML in database | Markdown files |

That's it — just write Markdown files and Jekyll handles the rest.
