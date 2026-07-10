class c_1703724_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h17;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703724_6;
    c_1703724_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz1zxxz0x11x101zz10zxx0010010zzzzxxzxxzxxxxzzzzxxzzzxxzxxzzxzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
