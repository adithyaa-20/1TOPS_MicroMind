class c_1702045_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h17;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702045_6;
    c_1702045_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0zxzxzx1x000x1zz1z000z01x10110zxzzzzzzzzzxxzzzxxxzzxxzzzzxzzxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
