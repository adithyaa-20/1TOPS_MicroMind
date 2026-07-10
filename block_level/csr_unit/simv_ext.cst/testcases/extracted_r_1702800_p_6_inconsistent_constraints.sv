class c_1702800_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702800_6;
    c_1702800_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x11z01xz01xzx10z1zxzxzz010xxx0z1xxzzxxxxxzxzzxxxxxzzzzxzxzxxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
