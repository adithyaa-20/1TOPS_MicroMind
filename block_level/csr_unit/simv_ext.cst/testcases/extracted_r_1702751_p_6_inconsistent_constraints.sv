class c_1702751_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h4;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702751_6;
    c_1702751_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xxx1x0x10110xx0x1xzxx11x00z11xz0xxxxxzzzxzxxxzxzxxxxzzxxzzzzxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
