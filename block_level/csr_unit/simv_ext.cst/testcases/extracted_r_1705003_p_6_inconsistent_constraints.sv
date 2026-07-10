class c_1705003_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1705003_6;
    c_1705003_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00z11100x0xz01xx1x10z1zz1101x0xzzzzzxzxxxxzxxxxxzxxzzzzxzxxzxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
