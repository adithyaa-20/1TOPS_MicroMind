class c_1702391_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h15;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702391_6;
    c_1702391_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11110zz0xxx111000x11z1xz10x01010xxzxzxzzzzxxxxxxzzxzzzzxzxzzxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
