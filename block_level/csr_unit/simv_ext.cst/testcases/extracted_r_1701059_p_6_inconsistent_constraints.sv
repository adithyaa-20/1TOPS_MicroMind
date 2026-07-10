class c_1701059_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hf;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701059_6;
    c_1701059_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1x001x0111010z10xz11x1z1xz1xxz1xxxxxzxzzzxzzzzxxxzzxxxxxzxzxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
