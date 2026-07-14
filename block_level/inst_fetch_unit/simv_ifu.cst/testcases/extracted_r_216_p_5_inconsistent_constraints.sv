class c_216_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_216_5;
    c_216_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz1xz00zx101z0xzzzzzzx0zzxz0xz1zxxzxzxxxzxxxzzxzxzxxxzxxzxzzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
