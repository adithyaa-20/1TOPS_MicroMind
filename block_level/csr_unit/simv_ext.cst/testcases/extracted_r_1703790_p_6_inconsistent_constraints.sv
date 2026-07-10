class c_1703790_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h17;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703790_6;
    c_1703790_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zzzx1x1xxx10x110000xzxx01x1zx10zxxxzxzzzxzxzzxzxxzzxxxzzzxzxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
