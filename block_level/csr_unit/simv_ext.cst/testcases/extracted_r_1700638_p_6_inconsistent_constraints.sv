class c_1700638_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h17;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700638_6;
    c_1700638_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z01zzzxz1x1110x10x0xx1100xxz1111zxxzxzzzzzxxzzxzxxxzxzzxxxzxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
