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
      ''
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
  if (or(== $scope 'all') (==s $scope 'agent')) {
    echo (str:join "\n" [
      'agent'
      '-------------------------------------------'
      ':: categories'
      '>> research and reasoning (high)'
      '     - nemotron-3.5-super-vl-free'
      '     - mimo-v2.6-flash'
      '>> complex coding (med)'
      '     - deepseek-v4.1-flash-free'
      '     - big-pickle'
      '>> simple tasks (low)'
      '     - nemotron-3.5-lightning'
      '     - gpt-5-nano'
      ''
    ])
  }
}
