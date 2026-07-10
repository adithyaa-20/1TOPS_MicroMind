class c_1705019_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h7;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1705019_6;
    c_1705019_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "10x00z100010x0z1zx0z11xz1011x1zxxzxzzxzzzxzxxxxxxxxxxxxzxzzxxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
