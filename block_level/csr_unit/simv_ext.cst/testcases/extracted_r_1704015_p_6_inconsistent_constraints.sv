class c_1704015_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h2;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704015_6;
    c_1704015_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0z11z00zxx1z11010xz1zx1xxx0110z0zxzxxzzxxxzzxxzxxxzzzxzzxzzzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
