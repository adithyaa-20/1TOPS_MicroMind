class c_1701529_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701529_6;
    c_1701529_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x011z1xz00xx010011xz00101000xzxzxxzzzzzxxxzxxzxxxxxxxxzzxzxxzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
