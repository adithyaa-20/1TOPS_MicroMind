class c_1701811_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701811_6;
    c_1701811_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0x00zxx00zxx011xx1x0zz00x010z00xzxxzxzxzzxxzxxzxzxzxxxxxxzzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
