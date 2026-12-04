---
layout: default
title: Characters
permalink: /characters/
characters:
  - name: "Gravel"
    image: "/img/characters/gravel.png"
    alt: "Gravel"
    bio: "Adolescent poodle-terrier mix. Devout and eager to serve the Gods. Has few friends."
  - name: "Saba"
    image: "/img/characters/saba.png"
    alt: "Saba"
    bio: "Gravel's older cat sister, a rebellious gray tabby."
  - name: "Agadir"
    image: "/img/characters/agadir.png"
    alt: "Agadir"
    bio: "An all-black cat with a white tip on his tail, leader of a cat gang, and Saba's boyfriend."
  - name: "Sarge"
    image: "/img/characters/sarge.png"
    alt: "Sarge"
    bio: "A large German Shepherd with a scarred eye, head of Dog Academy and chief of Patrol."
  - name: "The Abbess"
    image: "/img/characters/abbess.png"
    alt: "The Abbess"
    bio: "The head of the Temple, a huge Saint Bernard. Prizes pure blood and despises mixed breeds. And cats."
  - name: "Biscuit"
    image: "/img/characters/biscuit.png"
    alt: "Biscuit"
    bio: "A young dachshund from the Academy, ambitious and cunning, and Gravel's rival."
  - name: "Buksi and Bramble"
    image: "/img/characters/dobermans.png"
    alt: "Buksi and Bramble"
    bio: "Doberman brother and sister who guard the Temple entrance."
  - name: "Momma"
    image: "/img/characters/momma.png"
    alt: "Momma"
    bio: "The cat who raised Gravel and Saba."
  - name: "The Gods"
    image: "/img/characters/gods.png"
    alt: "Statue of the Gods"
    bio: "Mysterious entities who created the City and disappeared, leaving cats and dogs with the Gift."
---
<h1 class="title">Characters</h1>

<div class="columns is-multiline">
{% for c in page.characters %}
  {% include character.html c=c %}
{% endfor %}
</div>
