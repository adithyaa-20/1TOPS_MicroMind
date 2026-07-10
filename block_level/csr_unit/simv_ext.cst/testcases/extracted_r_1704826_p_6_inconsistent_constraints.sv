class c_1704826_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h12;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704826_6;
    c_1704826_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0x100001z00xzx0xx100x1z100x000x0zzzzzzzxzxzxzxxxzxzzzzzzzzxzzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
