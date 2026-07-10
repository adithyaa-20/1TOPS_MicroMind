class c_1701205_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h13;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701205_6;
    c_1701205_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0zz1zx10x1x0z1100x00xxxz10x1z11xxxxxzzxxxzzxxxzzzzxxxzzzxzzxzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
