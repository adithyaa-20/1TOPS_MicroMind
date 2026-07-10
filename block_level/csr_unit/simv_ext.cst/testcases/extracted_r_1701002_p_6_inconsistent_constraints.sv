class c_1701002_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1f;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701002_6;
    c_1701002_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11zzx11zxz1xzz111xz1z0z0011x0z10zxzzxzxzxxzxxxzzzxzxzxzzxzxxxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
