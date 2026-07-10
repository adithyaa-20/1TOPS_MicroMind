class c_1702007_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h18;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702007_6;
    c_1702007_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz00x00z0001011z0001zxx1z0x1zx1zxxzzzzxzzzxxzxzzzzzxxxxxxzzxzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
