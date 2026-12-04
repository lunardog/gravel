---
layout: default
title: Chapters
permalink: /chapters/
---
<h1 class="title is-font-heading">Chapters</h1>

{% for part in site.data.chapters %}
<h2 class="title is-4 mt-5 is-font-heading">{{ part.part | split: ":" | first }}</h2>
<ul class="content">
  {% for ch in part.chapters %}
    {% assign chapter_page = site.pages | where: "chapter", ch.number | first %}
    <li>
      {% if chapter_page %}
        <a href="{{ chapter_page.url | relative_url }}">Chapter {{ ch.number }}: {{ ch.title }}</a>
      {% else %}
        Chapter {{ ch.number }}: {{ ch.title }}
      {% endif %}
    </li>
  {% endfor %}
</ul>
{% endfor %}
