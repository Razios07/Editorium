#!/bin/bash

# Function to create a React app
create_react_app() {
    npx create-react-app /app/user/my-app
    mv /app/user/my-app/* /app/user/my-app/.* /app/user/ 2>/dev/null
    rmdir /app/user/my-app
}

# Function to create a Vue app
create_vue_app() {
    echo "Starting Vue app creation..."

    # Create a temporary directory for the Vue app
    mkdir -p /app/user/temp-vue-app
    cd /app/user/temp-vue-app

    # Create Vue app with a valid project name (e.g., my-app), suppressing all prompts
    yes | vue create my-app --default --packageManager npm --no-git

    # Move the files from the temp directory to the target directory
    mv /app/user/temp-vue-app/my-app/* /app/user/temp-vue-app/my-app/.* /app/user/ 2>/dev/null || true
    rmdir /app/user/temp-vue-app/my-app /app/user/temp-vue-app 2>/dev/null || true

    echo "Vue app creation completed."
}

# Function to create a Vite app
create_vite_app() {
    mkdir -p /app/user/temp-vite-app
    cd /app/user/temp-vite-app

    # Create the Vite app and suppress prompts
    npm init vite@latest my-app -- --template react --yes

    # Move the files from the temp directory to the target directory
    mv /app/user/temp-vite-app/my-app/* /app/user/temp-vite-app/my-app/.* /app/user/ 2>/dev/null || true
    rmdir /app/user/temp-vite-app/my-app /app/user/temp-vite-app 2>/dev/null || true
}

# Function to create a Next.js app using an example from GitHub
create_next_app() {
    npx create-next-app /app/user/my-app --use-npm
    git clone https://github.com/vercel/next-learn.git /tmp/next-learn
    mv /tmp/next-learn/basics/learn-starter/* /app/user/
    rm -rf /tmp/next-learn
    rmdir /app/user/my-app 2>/dev/null
}

# Function to create an Express app
create_express_app() {
    npx express-generator /app/user
}

# Function to set up a basic Java project
setup_java() {
    mkdir -p /app/user/src/main/java
    echo "public class Main { public static void main(String[] args) { System.out.println(\"Hello, Java!\"); } }" > /app/user/src/main/java/Main.java
}

# Function to set up a basic C++ project
setup_cpp() {
    echo "#include <iostream>\nint main() { std::cout << \"Hello, C++!\" << std::endl; return 0; }" > /app/user/main.cpp
}

# Function to set up a basic C project
setup_c() {
    echo "#include <stdio.h>\nint main() { printf(\"Hello, C!\\n\"); return 0; }" > /app/user/main.c
}

# Function to set up a basic Python project
setup_python() {
    echo "print('Hello, Python!')" > /app/user/main.py
}

# Function to set up a basic Ruby project
setup_ruby() {
    echo "puts 'Hello, Ruby!'" > /app/user/main.rb
}

# Function to clone a GitHub repository
clone_github_repo() {
    echo "Cloning GitHub repository: $GITHUB_REPO..."
    git clone "$GITHUB_REPO" /app/user
    if [ $? -ne 0 ]; then
        echo "Failed to clone the repository."
        return 1
    fi
}

# Function to create a Django app
create_django_app() {
   echo "Installing Django..."
    pip install django

    mkdir -p /app/user/temp-django-app
    cd /app/user/temp-django-app

    # Create a new Django project
    django-admin startproject my_project

    # Move the contents of the created project to the target directory and clean up
    mv my_project/* my_project/.* /app/user/ 2>/dev/null || true
    rmdir my_project 2>/dev/null || true
    rmdir /app/user/temp-django-app 2>/dev/null || true

    echo "Django app creation completed."
}

# Function to create a Spring Boot app
create_springboot_app() {
    mkdir -p /app/user/temp-springboot-app
    cd /app/user/temp-springboot-app

    # Download the Spring Boot project from Spring Initializr
    curl -L "https://start.spring.io/starter.zip?type=gradle-project&language=java&packaging=jar&javaVersion=11&dependencies=web&groupId=com.example&artifactId=my-app&name=my-app" -o my-app.zip

    # Unzip the project
    unzip my-app.zip -d my-app
    rm my-app.zip

    # Move the contents of the created project to the target directory and clean up
    mv my-app/* my-app/.* /app/user/ 2>/dev/null || true
    rmdir my-app 2>/dev/null || true
    rmdir /app/user/temp-springboot-app 2>/dev/null || true

    echo "Spring Boot app creation completed."
}

# Check if the user directory is empty
if [ -z "$(ls -A /app/user)" ]; then
    if [ ! -z "$GITHUB_REPO" ]; then
        clone_github_repo
    else
        # Create boilerplate based on the FRAMEWORK or LANGUAGE environment variable
        case $FRAMEWORK in
            react)
                create_react_app
                ;;
            vue)
                create_vue_app
                ;;
            vite)
                create_vite_app
                ;;
            next)
                create_next_app
                ;;
            express)
                create_express_app
                ;;
            django)
                create_django_app
                ;;
            springboot)
                create_springboot_app
                ;;
            *)
                case $LANGUAGE in
                    java)
                        setup_java
                        ;;
                    cpp)
                        setup_cpp
                        ;;
                    c)
                        setup_c
                        ;;
                    python)
                        setup_python
                        ;;
                    ruby)
                        setup_ruby
                        ;;
                    *)
                        echo "No framework or language specified. Starting with an empty project."
                        ;;
                esac
                ;;
        esac
    fi
fi

# Print versions of installed languages and frameworks
echo "Installed language versions:"
echo "Node.js: $(node --version)"
echo "Java: $(java --version | head -n 1)"
echo "Python: $(python3 --version)"
echo "Ruby: $(ruby --version)"
echo "Go: $(go version)"
echo "PHP: $(php --version | head -n 1)"
echo "GCC: $(gcc --version | head -n 1)"
echo "G++: $(g++ --version | head -n 1)"

# Navigate to the application directory
cd /app

# Start the Node.js application
node index.js
