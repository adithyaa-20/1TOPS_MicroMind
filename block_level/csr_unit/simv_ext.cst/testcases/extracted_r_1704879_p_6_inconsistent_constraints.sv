class c_1704879_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h11;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704879_6;
    c_1704879_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zzx0zzz11x1z1zzz0xxzzzz0zx1x11zxzzxzzzxzzzzzxxxxzxxxxzxxxxxxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
