use str

fn cheatsheet {|&scope='all'|
  echo (str:join "\n" [
    'cheatsheet'
    "===========================================\n" 
  ])

  if (or (==s $scope 'all') (==s $scope 'tmux')) {
    echo (str:join "\n" [
      'tmux'
      '-------------------------------------------'
      ':: session'
      'new named session        tmux new -s [name]'
      'attach name session:     tmux a -t [name]'
      'rename session:          <prefix> $'
      ''
      ':: panes'
      'toggle zoom:             <prefix> z'
      'kill pane:               <prefix> x'
      'show pane numbers:       <prefix> q'
    ])
  }
  if (or (==s $scope 'all') (==s $scope 'jj')) {
    echo (str:join "\n" [
      'jj'
      '-------------------------------------------'
      ':: session'
      'switch/track remote branch     jj bookmark track {name} --remote=origin'
      ''
    ])
  }
}
