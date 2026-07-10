class c_1704803_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1f;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704803_6;
    c_1704803_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01xz00z10x1x1xx0110011110zx1z0zzzzzxzxxzxzzzxzzxzzzzxzxzzzxxzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
