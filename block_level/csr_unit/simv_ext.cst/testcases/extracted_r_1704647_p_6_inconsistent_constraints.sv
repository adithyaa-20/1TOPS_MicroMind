class c_1704647_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1c;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704647_6;
    c_1704647_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xz0z00zz0z011x0x0x1x1z1000z1xz1xzxxxzzxxzxxzzxxzzzzxzxzzxxxzzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
