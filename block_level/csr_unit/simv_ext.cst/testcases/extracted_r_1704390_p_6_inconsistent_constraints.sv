class c_1704390_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hf;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704390_6;
    c_1704390_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x110x0x0x01110z101x00x0z0xzz0110zxzxxzzzzzxzxzxzxzzxxxzxzxxzxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
