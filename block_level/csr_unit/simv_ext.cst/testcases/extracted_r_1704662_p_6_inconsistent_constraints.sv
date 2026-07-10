class c_1704662_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1f;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704662_6;
    c_1704662_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01xz01101z00xx0xxz01x1xxz0zx0x00zzzxxxzzxxxxxzxxzzxzzzxxzxzxzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
