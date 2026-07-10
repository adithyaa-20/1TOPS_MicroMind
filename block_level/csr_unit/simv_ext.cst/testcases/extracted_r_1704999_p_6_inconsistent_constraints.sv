class c_1704999_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h13;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704999_6;
    c_1704999_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xx1xxzx1z101z10xzx0z101x10z11xzzzxxzxxzzxxxzzzxxzxzzxxxzxxxxzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
