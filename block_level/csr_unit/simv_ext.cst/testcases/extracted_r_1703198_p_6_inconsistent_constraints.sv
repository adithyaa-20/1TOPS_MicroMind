class c_1703198_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1d;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703198_6;
    c_1703198_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0x010111111xzzxx000xz0010x0111x0zxxzxxxzzxxzzzzxxzxzzxxxzxxzzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
