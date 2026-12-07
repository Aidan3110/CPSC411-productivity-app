# CPSC411-productivity-app
A productivity mobile app that offers users a diverse selection of interfaces to visualize and customize how they track their productivity

# Requirements 
Free Gemini API key from Google https://aistudio.google.com/apikey

# Setup
1. Clone the repo and open in Xcode
2. Create API Key at https://aistudio.google.com/apikey
3. Create API key file using the template Swift file template (New File from Template -> Swift file -> save as: Secret.swift -> Create). Then, copy this template for the key into the file and replace YOUR KEY HERE in the quotations with your key

enum Secret {
    static let geminiKey = "YOUR KEY HERE"
}

# Note
Secret.swift is git-ignored. Without an API key, you can still add events/task manually
