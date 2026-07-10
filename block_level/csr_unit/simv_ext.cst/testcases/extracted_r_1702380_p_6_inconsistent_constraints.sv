class c_1702380_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1b;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702380_6;
    c_1702380_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zx11xzzxx1xz1101z1xz1xx1x1z1xx0zzxxzzxxzxxxxxzxzxxxxxzxzxxzzxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
