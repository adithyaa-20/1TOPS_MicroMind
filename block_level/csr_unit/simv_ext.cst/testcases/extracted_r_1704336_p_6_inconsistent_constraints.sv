class c_1704336_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1c;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704336_6;
    c_1704336_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xxxxx1000zxx00001zzx00z1101zx01zxxxxxzxzxxzzzxzzzxzxzxzzxxxxxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
