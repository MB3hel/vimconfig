#!/usr/bin/env python3

import csv
import sys
import os

header="""
if exists("syntax_on")
    syntax reset
endif
highlight! clear
set background=dark
let g:colors_name = "{}"
"""
theme_name, _ = os.path.splitext(os.path.basename(sys.argv[1]))
print(header.format(theme_name))
with open(sys.argv[1], 'r') as f:
    reader = csv.DictReader(f)
    for row in reader:
        group = row["Group"]
        linkto = row["LinksTo"]
        if linkto.strip() != "":
            print(f"hi! link {group} {linkto}")
        else:
            cmd = f"hi! {group}"
            fields = reader.fieldnames[2:]
            for key in fields:
                value = row[key]
                value = value.replace("+", ",")
                if value.strip() == "":
                    value = "NONE"
                cmd += f" {key}={value}"
            print(cmd)

