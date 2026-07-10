class c_1704168_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704168_6;
    c_1704168_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xx0zzx1z00x1010xx0z0zz0z00zx11x1xxxzzxzxxxxzxxzxxzzxzxxzxzxxxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
