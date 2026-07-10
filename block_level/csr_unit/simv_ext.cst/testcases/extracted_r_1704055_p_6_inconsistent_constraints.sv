class c_1704055_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h9;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704055_6;
    c_1704055_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1x00zx111z100zxz111z011xzx10z00xzxxzzzxxzxzxzzxxzzzxxxxzzxzzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
