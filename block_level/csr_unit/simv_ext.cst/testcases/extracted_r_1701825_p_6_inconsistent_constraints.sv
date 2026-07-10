class c_1701825_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h14;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701825_6;
    c_1701825_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xx1z1zz0zxz1zzz1z11z101xzzzz11x1zxxxxzzzzxxxzxxxxxxzzxxxzzxxzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
