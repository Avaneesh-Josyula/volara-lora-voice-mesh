#!/bin/bash

# Compile the LaTeX document
pdflatex main.tex

# If compilation is successful, open the PDF in the background
if [ $? -eq 0 ]; then
    evince main.pdf &
else
    echo "LaTeX compilation failed."
fi
