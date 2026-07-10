class c_1704100_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h16;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704100_6;
    c_1704100_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0xz01x110zz111xz100zz00z001000zzzxzxzxzxxxzxxzxxxxxzxxxzzxzzxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
