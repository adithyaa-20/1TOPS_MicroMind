class c_1701232_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h6;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701232_6;
    c_1701232_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xz1zz1100xx0x1x1x11x001zx01x11z1zzzxzxxxxxxxxxzzxxzxzxxxzzzxzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
