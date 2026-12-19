# Proof corrections, SOFTX 103325 (checked 19 XII 2026)

Proof: iAuthor, docid DA8B6B70, PDF of 19 December 2026 02:18, 7 pages.
The PDF is kept outside the repository, in `../korekta-SOFTX103325/`.
Deadline for the corrections: Monday 21 XII 2026.

**Entered and saved 19 XII 2026, 03:46; submitted by Karol on 19 XII 2026.** iAuthor's comment box
failed, so no comment was used. Everything went in through the AQ replies:
- AQ1 and AQ3: "No action required";
- AQ2 as below;
- AQ4 also carries the Funding statement and the reference fixes;
- AQ5 also carries the section references, the underscores, fig14, docker and 890M.

The texts of AQ4 and AQ5 as entered:

> AQ4: Confirmed. Please change "(See Metadata)" in Section 1 to "(see Metadata)". Also: the Funding statement is missing; please restore: "Funding: This research did not receive any specific grant from funding agencies in the public, commercial, or not-for-profit sectors." References: [3] Neurospaces (capital N); [8] Hodgkin-Huxley (capitals); [11] title must begin "Arbor - a morphologically-detailed..." and Euromicro (capital E); [20] "w Instytucie Matematyki UMCS" (capitals).

> AQ5: Structure is correct. Please replace "Section 3(a)" with "Section 3.1" (1x) and "Section 3(d)" with "Section 3.4" (4x). Code font: remove the space after each underscore: hines_tree_eliminate (4x), chip_channel_multiloop, GENESIS_GPU_PRECISION=fp64, GENESIS_OCL_TREE_MAX_NCOMPTS=0. Section 3.2: file name is paper/figures/fig14_vm_equivalence.png (not "fig. 14"). Section 3.5: "docker build -t genesis25-cpu . &&" needs a space before the dot. "AMD Radeon 890 M" should be "AMD Radeon 890M" (3x).

## How it was checked

The proof text was compared word by word with the accepted PDF
(`manuscript_softwarex_revision.pdf` in this folder), the references one by one.
Tables 1 and 2 and the code spans were checked on rendered crops.

Checked with no remarks:
- all numbers in the text and tables;
- both metadata tables;
- the abstract, the five figures, the dates and the DOI;
- the CRediT content (Elsevier reorders the roles), the AI declaration, the competing-interest declaration and the acknowledgements, except for "890 M";
- the renumbering of Tables 2–4 to 1–3 and every reference to them.

The corresponding-author address (Kozminski University) is correct.

## Replies to the author queries

- **AQ1** (regular issue, not a special issue): No action required.
- **AQ2:** The surname of the second author is tagged incorrectly. Please tag: Karol (given name) Chlasta (surname); Grzegorz Marcin (given names) Wójcik (surname). Please correct accordingly the running head ("K. Chlasta and G.M. Wójcik"), the e-mail footnote ("gmwojcik@umcs.edu.pl (G.M. Wójcik)") and the "Please cite this article as" line ("Chlasta K, Wójcik GM.").
- **AQ3** (corresponding-author address): correct, No action required.
- **AQ4:** Confirmed. Please change "(See Metadata)" in Section 1 to "(see Metadata)", as in Section 2.3.
- **AQ5:** The section structure is correct. Since the subsections of Section 3 are now numbered, please replace "Section 3(a)" with "Section 3.1" (once, Section 2.2) and "Section 3(d)" with "Section 3.4" (four times: Sections 2.1, 2.2, 3.2 and 3.5).

## Further corrections (one comment to the typesetter)

1. Code font: remove the spaces after the underscores. Each name is one identifier.
   - "hines_ tree_ eliminate" → "hines_tree_eliminate" (4×: Contributions (b), Fig. 1 caption, Section 2.1 twice)
   - "chip_ channel_ multiloop" → "chip_channel_multiloop" (Fig. 1 caption)
   - "GENESIS_ GPU_ PRECISION=fp64" → "GENESIS_GPU_PRECISION=fp64" (Section 2.2)
   - "GENESIS_ OCL_ TREE_ MAX_ NCOMPTS=0" → "GENESIS_OCL_TREE_MAX_NCOMPTS=0" (Section 2.2)
2. Section 3.2, file name: "paper/figures/fig. 14_vm_equivalence.png" → "paper/figures/fig14_vm_equivalence.png".
3. Section 3.5, command: "docker build -t genesis25-cpu. &&" → "docker build -t genesis25-cpu . &&". The space before the dot is part of the command.
4. "AMD Radeon 890 M" → "AMD Radeon 890M" (product name, no space; 3×: table S4, Section 2.2, Acknowledgements).
5. The Funding statement of the accepted manuscript is missing. Please restore it: "Funding: This research did not receive any specific grant from funding agencies in the public, commercial, or not-for-profit sectors."
6. References, proper nouns lost to lower case:
   - [3] "neurospaces" → "Neurospaces";
   - [8] "hodgkin–huxley" → "Hodgkin–Huxley";
   - [11] the title begins "Arbor – a morphologically-detailed …" (the word "Arbor" is missing), and "euromicro" → "Euromicro";
   - [20] "w instytucie matematyki UMCS" → "w Instytucie Matematyki UMCS".

Co-author informed by e-mail on 19 XII 2026 ("SoftwareX: korekta GENESIS 2.5 wysłana (SOFTX 103325)").
Still to do: when the article is online, check the name tagging (Wójcik GM) and the Funding statement, then save the PDF and the "Available online" date.
