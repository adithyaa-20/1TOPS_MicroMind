class c_1704880_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hf;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704880_6;
    c_1704880_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "10010zz0z1xxxxxxzzzz01x100x01100xxzxxzzzxxxzzzzxzxxxxxzxxzzzxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
