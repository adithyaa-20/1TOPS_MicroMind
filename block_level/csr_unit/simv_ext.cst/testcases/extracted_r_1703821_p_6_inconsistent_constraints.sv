class c_1703821_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1f;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703821_6;
    c_1703821_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xzx0zxxx01x1xxzzx10x1x100zxxx10xxxxxxzxzxzxxxzxzzxzzzxzzxzzxzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
