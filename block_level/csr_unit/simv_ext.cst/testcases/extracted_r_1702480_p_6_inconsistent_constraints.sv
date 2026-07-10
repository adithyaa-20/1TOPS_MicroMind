class c_1702480_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h18;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702480_6;
    c_1702480_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0zzx10000x101xx0001z1001xz1xzx11xzxzzzzxxxzzxxxxzxxxxxxzzzzxzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
