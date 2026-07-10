class c_1703106_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'he;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703106_6;
    c_1703106_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0zxzx00x0z10z01x1xzxzzx0zx1011xxxxxzxxzzzzxzxzzzxxzxzxzxzzxzxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
