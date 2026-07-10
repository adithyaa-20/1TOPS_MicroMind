class c_1705029_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h16;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1705029_6;
    c_1705029_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00011zzzx100zzzz1011111x0xz11010zzxzzzxzzzxxzzxxxxzzxxxxzzzzzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
