class c_1703959_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h17;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703959_6;
    c_1703959_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1z0zx0xzxx111z1101z00z0z1z10x101xxzxzxzxzxzxzxzxzxxxzxxxzxzxzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
