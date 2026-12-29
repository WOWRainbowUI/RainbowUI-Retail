# Myslot

## [v6.4.0](https://github.com/tg123/myslot/tree/v6.4.0) (2026-12-28)
[Full Changelog](https://github.com/tg123/myslot/commits/v6.4.0) 

- Refuse to export a text without content (#171)  
    * Refuse to export a text without content  
    Exporting with everything selected empty made a text holding only the  
    character name and the two stock click bindings the game lists for everyone.  
    Print a message instead. The backup before an import is exempt, so importing  
    onto an empty character still works.  
    * Print what an export ignored  
    Clicking Export lists the ignored categories in chat, so it is clear why  
    something is missing from the text or why there was nothing to export.  
    ---------  
