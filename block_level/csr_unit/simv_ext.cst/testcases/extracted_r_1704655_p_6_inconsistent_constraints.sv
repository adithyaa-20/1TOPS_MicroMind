class c_1704655_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h19;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704655_6;
    c_1704655_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1zxx11xx0z010xzzx0zz0xz0xxx101zzzxzzzxzxzzzxxxzzxzzzxxxzzxxzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
