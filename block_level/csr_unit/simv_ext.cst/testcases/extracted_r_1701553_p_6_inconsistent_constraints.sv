class c_1701553_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1d;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701553_6;
    c_1701553_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00z0x0z1zxzz0x110z01zxx100x1z1xzxxzxxxxzzxxxxzxxzxxxxxxzzxxxzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
