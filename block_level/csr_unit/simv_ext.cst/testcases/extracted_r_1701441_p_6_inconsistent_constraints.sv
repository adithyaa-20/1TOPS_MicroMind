class c_1701441_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h18;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701441_6;
    c_1701441_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0101xxz1x10xzxzz1011100z110z1x0zzzxxzxzzzzzzxzzxxxzzxxxxzxxzzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
