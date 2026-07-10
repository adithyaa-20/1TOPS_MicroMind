class c_1703308_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h9;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703308_6;
    c_1703308_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1zzx11x1x011101zzx0zzxzxxzxz1xzzzzzzxxzzzxxzzxzzzxzxxzxxzxzxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
