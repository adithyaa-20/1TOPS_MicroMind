class c_1700561_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1a;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700561_6;
    c_1700561_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0z01x011xx011zxxz1z1100x000000z1xzzxzzxxzxxxzzxxzzxxxzzxxxxxxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
