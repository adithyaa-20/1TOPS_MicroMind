class c_4_7;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:47)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_4_7;
    c_4_7 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xxxzzx111z1zz10zx101zxxzxz11xz01xzxxzxxzxzxxxzxzzxzxzxxzxzzzxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
