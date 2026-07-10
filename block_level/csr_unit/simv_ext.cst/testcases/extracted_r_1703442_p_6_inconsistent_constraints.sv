class c_1703442_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703442_6;
    c_1703442_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zx0xzx1zx000x11zxx0z1xxx1z000xzxxzzxzzzzxzxzxxxzzzzzxzxxxxxzxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
