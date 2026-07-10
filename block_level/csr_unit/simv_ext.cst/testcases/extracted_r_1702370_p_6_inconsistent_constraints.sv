class c_1702370_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1f;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702370_6;
    c_1702370_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11xz0zx0zzzzzx1xz10zx1110z10x0xxxxxzzzxxzxxxzxxzzzxxxxxzzzxzxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
