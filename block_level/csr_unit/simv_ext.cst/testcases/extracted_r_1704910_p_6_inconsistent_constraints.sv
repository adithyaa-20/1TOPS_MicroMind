class c_1704910_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'he;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704910_6;
    c_1704910_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01xz10zx1xz1x1xzx0xzxz11z0z1z1zzzxxxzxxzzxzxxzzxzzzxxzxzzxzzxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
