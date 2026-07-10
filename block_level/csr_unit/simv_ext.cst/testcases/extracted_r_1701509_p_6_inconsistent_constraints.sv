class c_1701509_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h3;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701509_6;
    c_1701509_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xx11xx0x0x0x00010z101xz10x00zx1xxzzzzxzzxxxxzzzxxzxzzzxzzxzxxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
