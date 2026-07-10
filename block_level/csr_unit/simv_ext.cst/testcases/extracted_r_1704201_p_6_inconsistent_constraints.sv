class c_1704201_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704201_6;
    c_1704201_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x00110z1xxz100xxz0z1zz10zx010z1xzzzxzzzzzxzxxzzxxzxzzzzzxzxxzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
