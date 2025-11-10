flowchart TD
    Start[User launches app] --> CheckAuth[Check user authentication]
    CheckAuth -->|Authenticated| Dashboard[Display player dashboard]
    CheckAuth -->|Not authenticated| LoginPage[Show login or signup page]
    LoginPage --> AuthFlow[User submits credentials]
    AuthFlow --> CheckAuth
    Dashboard --> ViewStats[View player stats and inventory]
    Dashboard --> GameAPI[Interact with game API]
    GameAPI --> APIDecision{API request type}
    APIDecision -->|Submit score| SubmitScore[Submit score endpoint]
    APIDecision -->|Fetch player data| GetPlayerData[Fetch player data endpoint]
    APIDecision -->|Fetch leaderboard| GetLeaderboard[Fetch leaderboard endpoint]
    SubmitScore --> DBWrite[Write data to PostgreSQL]
    GetPlayerData --> DBRead[Read data from PostgreSQL]
    GetLeaderboard --> DBRead
    DBWrite --> GameAPI
    DBRead --> GameAPI
    Dashboard --> AdminPanel[Open admin panel]
    AdminPanel --> AdminAuth{Verify admin rights}
    AdminAuth -->|Authorized| ManagePlayers[Manage player records]
    AdminAuth -->|Not authorized| AccessDenied[Show access denied]
    ManagePlayers --> GameAPI