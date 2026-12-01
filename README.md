# Hybrid-Encryption-Tool

How to use:
- Create a test.txt file with data
- Run: sed -i 's/\r$//' fileName --> for each of the .sh files
- Compile each sh file: chmod +x fileName
- Run: 

    ./KeyGeneration (Asks for a passphrase)

    ./Encryption
    
    ./Decryption (Asks for the passphrase)

Testing: 

- Test 1: Compares Round Trip encryption and decryption
- Test 2: Tests decryption with the wrong private key
- Test 3: Flips one bit in each component (wrapped keys, IV, ciphertext, tag)
- Test 4: Experiment removing the MAC and analyzing the output
- Test 5: Reuse the key and IV and show how the output

