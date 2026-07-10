class c_1702398_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hf;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702398_6;
    c_1702398_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1zxz0x101010z1zz1101101z10zxxz01zxzzxzxxxxzzzxzzzzzxxzxxxxxzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
