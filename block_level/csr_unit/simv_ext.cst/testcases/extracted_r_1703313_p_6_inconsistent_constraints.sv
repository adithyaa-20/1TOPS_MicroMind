class c_1703313_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hc;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703313_6;
    c_1703313_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0000zx0xz11110x00z0zxx1z0x0zxzzxxxxxzzzxxzxxxzxzxzzxzxxzxzzzxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
