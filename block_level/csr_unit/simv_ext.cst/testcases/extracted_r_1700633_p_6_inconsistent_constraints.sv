class c_1700633_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h17;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700633_6;
    c_1700633_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz1x1zz0z1x1xzzx0z001x11xz11zx0xxxxxxzxxxxzzxxzzxzxxzxxxxzzzxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
