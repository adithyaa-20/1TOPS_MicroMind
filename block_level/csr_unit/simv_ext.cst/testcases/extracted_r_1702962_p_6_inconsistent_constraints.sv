class c_1702962_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h11;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702962_6;
    c_1702962_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0z0x010x1x111z0zz01zzzxzz0zz0zzxzxxzxxxxxzxxxxzxxzzzzxzxxxxxxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
