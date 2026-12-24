# FULL STACK DEVELOPMENT – APP.JS COMPLETE CODE
## Programs 9, 10, 11 and 12

**Important:** Each program has its own separate `app.js`. Do not combine all four programs into one project. Use the corresponding code for each lab experiment.

---

# PROGRAM 9 – Passport Local Strategy

**Install packages:**
```bash
npm install passport passport-local express-session
```

**app.js**
```javascript
var createError = require('http-errors');
var express = require('express');
var path = require('path');
var cookieParser = require('cookie-parser');
var logger = require('morgan');

var session = require('express-session');
var passport = require('passport');
var LocalStrategy = require('passport-local').Strategy;

var indexRouter = require('./routes/index');
var usersRouter = require('./routes/users');

var app = express();

// Passport Local Strategy
passport.use(new LocalStrategy(
    function(username, password, done) {
        if (username === 'student' && password === '1234') {
            return done(null, {
                id: 1,
                username: 'student'
            });
        } else {
            return done(null, false);
        }
    }
));

// Serialize user
passport.serializeUser(function(user, done) {
    done(null, user.id);
});

// Deserialize user
passport.deserializeUser(function(id, done) {
    if (id === 1) {
        done(null, {
            id: 1,
            username: 'student'
        });
    } else {
        done(null, false);
    }
});

// View engine setup
app.set('views', path.join(__dirname, 'views'));
app.set('view engine', 'jade');

app.use(logger('dev'));
app.use(express.json());
app.use(express.urlencoded({ extended: false }));
app.use(cookieParser());

// Session configuration
app.use(session({
    secret: 'fsd-secret-key',
    resave: false,
    saveUninitialized: false
}));

// Passport middleware
app.use(passport.initialize());
app.use(passport.session());

app.use(express.static(path.join(__dirname, 'public')));

// Login route
app.post('/login',
    passport.authenticate('local'),
    function(req, res) {
        res.send('Login Successful! Welcome ' + req.user.username);
    }
);

app.use('/', indexRouter);
app.use('/users', usersRouter);

// Profile route
app.get('/profile', function(req, res) {
    if (req.isAuthenticated()) {
        res.send('<h2>Welcome ' + req.user.username +
            '</h2><p>Login Successful!</p><a href="/logout">Logout</a>');
    } else {
        res.redirect('/login');
    }
});

// Logout route
app.get('/logout', function(req, res, next) {
    req.logout(function(err) {
        if (err) {
            return next(err);
        }
        res.redirect('/login');
    });
});

// Catch 404
app.use(function(req, res, next) {
    next(createError(404));
});

// Error handler
app.use(function(err, req, res, next) {
    res.locals.message = err.message;
    res.locals.error = req.app.get('env') === 'development' ? err : {};

    res.status(err.status || 500);
    res.render('error');
});

module.exports = app;
```

---

# PROGRAM 10 – Role-Based Routing

**No additional package required.**

**app.js**
```javascript
var createError = require('http-errors');
var express = require('express');
var path = require('path');
var cookieParser = require('cookie-parser');
var logger = require('morgan');

var indexRouter = require('./routes/index');
var usersRouter = require('./routes/users');

var app = express();

// View engine setup
app.set('views', path.join(__dirname, 'views'));
app.set('view engine', 'jade');

app.use(logger('dev'));
app.use(express.json());
app.use(express.urlencoded({ extended: false }));
app.use(cookieParser());

app.use(express.static(path.join(__dirname, 'public')));

app.use('/', indexRouter);
app.use('/users', usersRouter);

// Role-based middleware
function checkRole(role) {
    return function(req, res, next) {
        if (req.headers.role === role) {
            next();
        } else {
            res.status(403).send('Access Denied');
        }
    };
}

// User route
app.get('/user', checkRole('user'), function(req, res) {
    res.send('Welcome User');
});

// Admin route
app.get('/admin', checkRole('admin'), function(req, res) {
    res.send('Welcome Admin');
});

// Catch 404
app.use(function(req, res, next) {
    next(createError(404));
});

// Error handler
app.use(function(err, req, res, next) {
    res.locals.message = err.message;
    res.locals.error = req.app.get('env') === 'development' ? err : {};

    res.status(err.status || 500);
    res.render('error');
});

module.exports = app;
```

---

# PROGRAM 11 – Traditional Server-Based Session Management

**Install package:**
```bash
npm install express-session
```

**app.js**
```javascript
var createError = require('http-errors');
var express = require('express');
var path = require('path');
var cookieParser = require('cookie-parser');
var logger = require('morgan');

var session = require('express-session');

var indexRouter = require('./routes/index');
var usersRouter = require('./routes/users');

var app = express();

// View engine setup
app.set('views', path.join(__dirname, 'views'));
app.set('view engine', 'jade');

app.use(logger('dev'));
app.use(express.json());
app.use(express.urlencoded({ extended: false }));
app.use(cookieParser());

// Session configuration
app.use(session({
    secret: 'mySecretKey',
    resave: false,
    saveUninitialized: true
}));

app.use(express.static(path.join(__dirname, 'public')));

app.use('/', indexRouter);
app.use('/users', usersRouter);

// Login route
app.get('/login', function(req, res) {
    req.session.username = 'student';
    res.send('Login Successful. Session Created');
});

// Protected Profile Route
app.get('/profile', function(req, res) {
    if (req.session.username) {
        res.send('Welcome ' + req.session.username);
    } else {
        res.send('Please Login First');
    }
});

// Logout route
app.get('/logout', function(req, res) {
    req.session.destroy(function(err) {
        if (err) {
            return res.send('Error in Logout');
        }

        res.send('Logout Successful. Session Destroyed');
    });
});

// Catch 404
app.use(function(req, res, next) {
    next(createError(404));
});

// Error handler
app.use(function(err, req, res, next) {
    res.locals.message = err.message;
    res.locals.error = req.app.get('env') === 'development' ? err : {};

    res.status(err.status || 500);
    res.render('error');
});

module.exports = app;
```

---

# PROGRAM 12 – JWT-Based Secure Session Management

**Install package:**
```bash
npm install jsonwebtoken
```

**app.js**
```javascript
var createError = require('http-errors');
var express = require('express');
var path = require('path');
var cookieParser = require('cookie-parser');
var logger = require('morgan');

var jwt = require('jsonwebtoken');

var indexRouter = require('./routes/index');
var usersRouter = require('./routes/users');

var app = express();

var JWT_SECRET = 'myJWTSecretKey';

// View engine setup
app.set('views', path.join(__dirname, 'views'));
app.set('view engine', 'jade');

app.use(logger('dev'));
app.use(express.json());
app.use(express.urlencoded({ extended: false }));
app.use(cookieParser());

app.use(express.static(path.join(__dirname, 'public')));

app.use('/', indexRouter);
app.use('/users', usersRouter);

// Login Route - Generate JWT Token
app.post('/login', function(req, res) {

    var username = req.body.username;
    var password = req.body.password;

    if (username === 'student' && password === '1234') {

        var token = jwt.sign(
            { username: username },
            JWT_SECRET,
            { expiresIn: '1h' }
        );

        res.json({
            message: 'Login Successful',
            token: token
        });

    } else {
        res.status(401).send('Invalid Username or Password');
    }
});

// Middleware to verify JWT Token
function verifyToken(req, res, next) {

    var authHeader = req.headers['authorization'];

    var token = authHeader && authHeader.split(' ')[1];

    if (!token) {
        return res.status(401).send('Access Denied. Token Missing');
    }

    jwt.verify(token, JWT_SECRET, function(err, decoded) {

        if (err) {
            return res.status(403).send('Invalid or Expired Token');
        }

        req.user = decoded;
        next();
    });
}

// Protected Profile Route
app.get('/profile', verifyToken, function(req, res) {
    res.send('Welcome ' + req.user.username);
});

// Catch 404
app.use(function(req, res, next) {
    next(createError(404));
});

// Error handler
app.use(function(err, req, res, next) {
    res.locals.message = err.message;
    res.locals.error = req.app.get('env') === 'development' ? err : {};

    res.status(err.status || 500);
    res.render('error');
});

module.exports = app;
```

---

# COMMON IMPORTANT POINTS

1. All four programs use the existing Express Generator project.
2. Save the code in `app.js`.
3. Start the application using:
```bash
npm start
```
4. Do not add `app.listen()` because the existing `bin/www` starts the server.
5. The demonstration username is `student` and password is `1234` wherever applicable.

**Remember the main difference:**

| Program | Main concept |
|---|---|
| 9 | Passport Local Strategy |
| 10 | Role-Based Routing |
| 11 | Server-Based Sessions |
| 12 | JWT Authentication |
