---
title: OpenScope Automation
date: '2017-11-03T00:00:00+00:00'
permalink: "/openscope-automation/"
tags:
- hardware project
source_path: openscope-automation/index.html
historical: true
excerpt: Shapeoko desktop CNC machine
image: "/assets/images/reports/2017-11-3-openscope-automation/progress1.jpg"
---

## Progress

<figure class="image-gallery">
<img src="{{ '/assets/images/reports/2017-11-3-openscope-automation/progress1.jpg' | relative_url }}" alt="" loading="lazy" decoding="async">
<img src="{{ '/assets/images/reports/2017-11-3-openscope-automation/progress2.jpg' | relative_url }}" alt="" loading="lazy" decoding="async">
<img src="{{ '/assets/images/reports/2017-11-3-openscope-automation/progress3.jpg' | relative_url }}" alt="" loading="lazy" decoding="async">
</figure>

<figure class="image-gallery">
<img src="{{ '/assets/images/reports/2017-11-3-openscope-automation/progress4.jpg' | relative_url }}" alt="" loading="lazy" decoding="async">
<img src="{{ '/assets/images/reports/2017-11-3-openscope-automation/progress5.jpg' | relative_url }}" alt="" loading="lazy" decoding="async">
<img src="{{ '/assets/images/reports/2017-11-3-openscope-automation/progress6.jpg' | relative_url }}" alt="" loading="lazy" decoding="async">
</figure>

## Goals

- This project centres around high-throughput screening of bacterial colonies and immature plants using a [microscope](https://2015.igem.org/Team:Cambridge-JIC/Project) mounted on a desktop CNC machine (a large x,y,z-translation system; see below)

<figure class="image-gallery">
<img src="{{ '/assets/images/reports/2017-11-3-openscope-automation/shapeoko.jpg' | relative_url }}" alt="" loading="lazy" decoding="async">
</figure>

**Shapeoko desktop CNC machine**

- Ultimately, the goal is to develop a robot that can screen colonies for a pre-programmed characteristic (e.g. diameter, fluorescence etc.) reliably, and faster than a human.
- The requirements for the screening robot are that it must be able to screen relatively large numbers of samples, that different varieties of sample can be used, that new experiments can be programmed in by scientists and that the screening is reliable.

## Specific Tasks

1. Constructing the desktop CNC machine using a pre-purchased kit (from instructions)
2. Designing a 3D-printed microscope module to attach to the ‘head’ of the CNC machine
3. Integrating the microscope electronics (Raspberry Pi, Arduino) with the CNC machine
4. Improving current software for the control of the CNC (user-interface), for the implementation of difference experiment ‘modules’ and for image-recognition
5. Improving current image-stitching software to allow the creation of a Google-maps like interface for the sample field
6. Designing the optics module to allow macroscopic and microscopic imaging as needed (depending on how well things go, this may include implementing fluorescence imaging)
7. Running experiments using real-world biological samples/mimics to test the prototypes
8. Comprehensive hardware documentation so that other groups can reproduce the product easily
9. Writing-up of results, and ideally publication
