class c_1700275_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1e;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700275_6;
    c_1700275_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "10z1z1011zz000z0x100x1zz0101z0xxxzzzxzzzxxzzzxzzxxzzxzxzzzzxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
