class c_1705054_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h6;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1705054_6;
    c_1705054_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1010zz1xxx111xx0x10xx1x10z01x0zxzxzzxzzzxxxxxzzxxzxxxxxzzzxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
