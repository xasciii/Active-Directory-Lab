@echo off
net use S: /delete /y
net use S: \\ASC-DC01\Sales$ /persistent:no
