class c_1703516_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1a;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703516_6;
    c_1703516_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz01x0z011xz11zzz1z00011z00zz001xzxzxzzxzzxxzzzzzxzxzzxzzxzxxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
