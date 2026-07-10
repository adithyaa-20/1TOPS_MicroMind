class c_1700973_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hd;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700973_6;
    c_1700973_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z10z1z1xz1xzx11zx0001xz1zxzz1101xxxzxxxxzxxzxxzxxzzxzzxzzzzzzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
