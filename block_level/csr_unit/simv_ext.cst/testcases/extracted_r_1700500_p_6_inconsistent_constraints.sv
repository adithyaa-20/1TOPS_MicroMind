class c_1700500_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h10;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700500_6;
    c_1700500_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x01zz1x10xxx01xx0110zxx11zxx1101zxzxxzzxxzxzzzzzzzxzzxzzzzzzzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
