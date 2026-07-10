class c_1704770_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h17;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704770_6;
    c_1704770_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "001100z1xzx0x1z11x10z1z00x0xxzzzzxzzxxzxxxxxzzxzxxzzxzxzxxxzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
