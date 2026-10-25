use utils/main
use utils/man
use utils/pen
use utils/tools

#+----------------------------------------------------+
#| utility functions to be exposed directly on rc.elv |
#+----------------------------------------------------+
edit:add-var .cheatsheet~   $man:cheatsheet~

edit:add-var for-each~      $main:for-each~
edit:add-var mv-each~       $main:mv-each~
edit:add-var replace-each~  $main:replace-each~

edit:add-var .f-each~       $main:for-each~
edit:add-var .m-each~       $main:mv-each~
edit:add-var .r-each~       $main:replace-each~
edit:add-var .host-ip~      $main:host-ip~
edit:add-var .scaffold~     $main:scaffold-cli~

edit:add-var .pen~          $pen:css-cli~

edit:add-var .rbw-get~      $tools:rbw-get~

